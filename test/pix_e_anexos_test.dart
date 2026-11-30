import 'dart:typed_data';

import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/avisos.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/pix.dart';
import 'package:avia/dominio/situacao.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;
  final hoje = DateTime(2027, 1, 10);

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<int> boleto({DateTime? pagoEm, String? pix, DateTime? vencimento}) =>
      banco
          .into(banco.boletos)
          .insert(
            BoletosCompanion.insert(
              descricao: 'Aluguel',
              vencimento: vencimento ?? hoje,
              quemArca: QuemArca.eu,
              pagoEm: Value(pagoEm),
              chavePix: Value(pix),
            ),
          );

  Future<int> cobranca(int pessoa, {int? grupo, required int valor}) async {
    final compra = await banco
        .into(banco.compras)
        .insert(
          ComprasCompanion.insert(
            descricao: 'Casa',
            dataCompra: DateTime(2026, 11),
            valorTotal: valor,
            grupoId: Value(grupo),
          ),
        );
    final parcela = await banco
        .into(banco.parcelas)
        .insert(
          ParcelasCompanion.insert(
            compraId: compra,
            numero: 1,
            competencia: '2026-11',
            valor: valor,
          ),
        );
    return banco
        .into(banco.cobrancas)
        .insert(
          CobrancasCompanion.insert(
            parcelaId: parcela,
            pessoaId: pessoa,
            valor: valor,
            vencimento: DateTime(2026, 11, 10),
          ),
        );
  }

  Future<void> anexo({int? boletoId, int? cobrancaId}) => repositorio.anexar(
    boletoId: boletoId,
    cobrancaId: cobrancaId,
    tipo: TipoDeAnexo.comprovante,
    nome: 'foto.jpg',
    dados: Uint8List.fromList([1, 2, 3]),
  );

  test('apaga anexos 30 dias depois de pago ou do grupo encerrado', () async {
    final pessoa = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    final grupo = await banco
        .into(banco.grupos)
        .insert(
          GruposCompanion.insert(
            nome: 'Praia',
            encerradoEm: Value(DateTime(2026, 12)),
          ),
        );
    final pagoHaMuito = await boleto(pagoEm: DateTime(2026, 12));
    final pagoAgora = await boleto(pagoEm: DateTime(2027, 1, 5));
    final pendente = await boleto();
    final doGrupo = await cobranca(pessoa, grupo: grupo, valor: 100);
    final recebida = await cobranca(pessoa, valor: 50);
    final aberta = await cobranca(pessoa, valor: 80);
    await banco
        .into(banco.recebimentos)
        .insert(
          RecebimentosCompanion.insert(
            cobrancaId: recebida,
            valor: 50,
            recebidoEm: DateTime(2026, 11, 20),
          ),
        );
    for (final id in [pagoHaMuito, pagoAgora, pendente]) {
      await anexo(boletoId: id);
    }
    for (final id in [doGrupo, recebida, aberta]) {
      await anexo(cobrancaId: id);
    }

    expect(await repositorio.limparAnexosAntigos(hoje), 3);

    final restantes = await banco.select(banco.anexos).get();
    expect(restantes.map((a) => a.boletoId).whereType<int>().toSet(), {
      pagoAgora,
      pendente,
    });
    expect(restantes.map((a) => a.cobrancaId).whereType<int>().toSet(), {
      aberta,
    });
    expect(await repositorio.observarTamanhoDosAnexos().first, 9);
    expect(await repositorio.limparAnexosAntigos(hoje), 0);
  });

  test('conta com chave Pix fica pronta e o aviso oferece copiar', () async {
    final id = await boleto(
      pix: 'ana@exemplo.com',
      vencimento: DateTime(2027, 1, 11),
    );
    final item = BoletoDetalhado(
      boleto: await (banco.select(
        banco.boletos,
      )..where((b) => b.id.equals(id))).getSingle(),
    );

    expect(item.ehPix, isTrue);
    expect(item.paraPagar, 'ana@exemplo.com');
    expect(situacaoDoBoleto(item), SituacaoBoleto.pronta);

    final avisos = planejarAvisos(
      boletos: [item],
      cobrancas: const [],
      agora: hoje,
      config: const ConfigAvisos(),
    );
    expect(avisos.first.pix, isTrue);
    expect(avisos.first.acao, 'boleto:$id');
    expect(avisos.first.corpo, isNot(contains('Falta o código')));
  });

  test('lê e confere o Pix copia e cola', () {
    const semCrc =
        '0002012618'
        '0014br.gov.bcb.pix'
        '5406123.45'
        '5802BR6304';
    final copiaECola = semCrc + crc16(semCrc);

    expect(validarPixDePagamento(copiaECola), isNull);
    expect(valorDoPixCopiaECola(copiaECola), 12345);
    expect(
      validarPixDePagamento('${copiaECola.substring(0, 20)}0000'),
      isNotNull,
    );
    expect(validarPixDePagamento('ana@exemplo.com'), isNull);
    expect(validarPixDePagamento('ana @exemplo.com'), isNotNull);
    expect(validarPixDePagamento(''), isNull);
  });

  test('conta que repete leva a chave Pix para o próximo mês', () async {
    await repositorio.salvarBoleto(
      BoletosCompanion(
        descricao: const Value('Diarista'),
        vencimento: Value(DateTime(2027, 1, 15)),
        quemArca: const Value(QuemArca.eu),
        chavePix: const Value('11999998888'),
      ),
      repetirTodoMes: true,
      hoje: hoje,
    );
    await repositorio.gerarRecorrencias(DateTime(2027, 3, 1));

    final boletos = await banco.select(banco.boletos).get();
    expect(boletos.length, greaterThan(1));
    expect(boletos.every((b) => b.chavePix == '11999998888'), isTrue);
  });

  test('encerra e reabre o grupo', () async {
    final grupo = await banco
        .into(banco.grupos)
        .insert(GruposCompanion.insert(nome: 'Praia'));
    await repositorio.definirEncerramento(grupo, hoje);
    expect((await banco.select(banco.grupos).getSingle()).encerradoEm, hoje);
    await repositorio.definirEncerramento(grupo, null);
    expect((await banco.select(banco.grupos).getSingle()).encerradoEm, isNull);
  });
}
