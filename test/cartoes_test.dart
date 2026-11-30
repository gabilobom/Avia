import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/boleto.dart';
import 'package:avia/dominio/busca_de_codigo.dart';
import 'package:avia/dominio/importacao.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/dominio/pix.dart';
import 'package:avia/dominio/situacao.dart';
import 'package:avia/servicos/nuvem.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;
  final hoje = DateTime(2027, 1, 3);

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<List<Boleto>> faturas() =>
      (banco.select(banco.boletos)
            ..where((b) => b.cartaoId.isNotNull())
            ..orderBy([(b) => OrderingTerm.asc(b.competencia)]))
          .get();

  test('cada cartão gera a fatura do mês com a soma das compras', () async {
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    final cartao = await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank',
        fechamento: 5,
        vencimento: 12,
      ),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Geladeira',
        valorTotal: 30000,
        quantidade: 3,
        dataCompra: DateTime(2027, 1, 2),
        primeiroVencimento: DateTime(2027, 1, 12),
        partes: [Parte(pessoaId: ana, valor: 15000)],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);

    final geradas = await faturas();
    expect(geradas.map((f) => f.competencia), [
      '2027-01',
      '2027-02',
      '2027-03',
    ]);
    expect(geradas.map((f) => f.valorCentavos), [10000, 10000, 10000]);
    expect(geradas.first.descricao, 'Fatura Nubank');
    expect(geradas.first.vencimento, DateTime(2027, 1, 12));

    final detalhada = BoletoDetalhado(boleto: geradas.first);
    expect(detalhada.faltaCodigo, isFalse);
    expect(situacaoDoBoleto(detalhada), SituacaoBoleto.pronta);

    await (banco.update(
      banco.boletos,
    )..where((b) => b.id.equals(geradas.first.id))).write(
      const BoletosCompanion(
        valorCentavos: Value(12345),
        valorDigitado: Value(true),
      ),
    );
    await repositorio.salvarCartao(
      const CartoesDeCreditoCompanion(nome: Value('Roxinho')),
      id: cartao,
    );
    await repositorio.gerarRecorrencias(hoje);
    final depois = await faturas();
    expect(depois.first.valorCentavos, 12345);
    expect(depois.every((f) => f.descricao == 'Fatura Roxinho'), isTrue);
    expect(depois, hasLength(3));

    await repositorio.excluirCartao(cartao);
    expect(await faturas(), isEmpty);
    expect(await banco.select(banco.compras).get(), hasLength(1));
  });

  test('cartão antigo dos ajustes vira cadastro e leva as compras', () async {
    await banco
        .into(banco.compras)
        .insert(
          ComprasCompanion.insert(
            descricao: 'Mercado',
            dataCompra: hoje,
            valorTotal: 100,
          ),
        );
    await repositorio.migrarCartao(10, 17);
    await repositorio.migrarCartao(1, 2);

    final cartoes = await banco.select(banco.cartoesDeCredito).get();
    expect(cartoes.single.fechamento, 10);
    expect(
      (await banco.select(banco.compras).getSingle()).cartaoId,
      cartoes.single.id,
    );
  });

  test('categoria guarda cor e orçamento', () async {
    final id = await repositorio.salvarCategoria(
      nome: 'Mercado',
      cor: 0xFF4F8A6B,
      limite: 50000,
    );
    await repositorio.salvarCategoria(id: id, nome: 'Feira', cor: null);
    final categoria = await banco.select(banco.categorias).getSingle();
    expect(categoria.nome, 'Feira');
    expect(categoria.cor, isNull);
  });

  test('acha linha digitável e Pix no corpo do e-mail', () {
    const semCrc =
        '0002012618'
        '0014br.gov.bcb.pix'
        '540550.00'
        '5802BR6304';
    final pix = semCrc + crc16(semCrc);
    final html =
        '<p>Olá!</p><p>Linha digitável: '
        '<b>846700000017435900240209024050002435842210108119</b></p>'
        '<div>Pix copia e cola:<br>${pix.substring(0, 30)}\n'
        '${pix.substring(30)}</div>';
    final texto = textoDoHtml(html);

    final codigos = encontrarCodigos(texto, hoje);
    expect(codigos, hasLength(1));
    expect(lerCodigoBoleto(codigos.single.linhaDigitavel, hoje), isNotNull);
    expect(encontrarPix(texto), [pix]);
    expect(valorDoPixCopiaECola(encontrarPix(texto).single), 5000);
    expect(encontrarPix('sem pix aqui 000201 6304ABCD'), isEmpty);
  });

  test('nome do backup no Drive leva data e hora', () {
    expect(
      nomeDoBackup(DateTime(2027, 3, 4, 5, 6, 7)),
      'Avia_controle_financeiro_2027-03-04_05-06-07.json',
    );
  });
}
