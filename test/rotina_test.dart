import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/avisos.dart';
import 'package:avia/dominio/bancos.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/dominio/recorrencia.dart';
import 'package:avia/servicos/backup.dart';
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

  Future<int> criarPessoa() async {
    await repositorio.salvarPessoa(nome: 'Ana', telefone: '85999990000');
    return (await banco.select(banco.pessoas).get()).last.id;
  }

  Future<void> criarMensal(DateTime vencimento) => repositorio.salvarBoleto(
    BoletosCompanion.insert(
      descricao: 'Internet',
      valorCentavos: const Value(11990),
      vencimento: vencimento,
      linhaDigitavel: const Value('123'),
      quemArca: QuemArca.familia,
    ),
    repetirTodoMes: true,
    hoje: hoje,
  );

  Future<List<Boleto>> boletos() async =>
      (await banco.select(banco.boletos).get())
        ..sort((a, b) => a.vencimento.compareTo(b.vencimento));

  test('calcula os meses pendentes e o último dia do mês', () {
    expect(competenciasPendentes('2026-11', hoje), [
      '2026-12',
      '2027-01',
      '2027-02',
    ]);
    expect(competenciasPendentes('2027-02', hoje), isEmpty);
    expect(dataNaCompetencia('2027-02', 31), DateTime(2027, 2, 28));
  });

  test('gera o boleto do mês seguinte uma única vez e sem código', () async {
    await criarMensal(DateTime(2027, 1, 31));

    await repositorio.gerarRecorrencias(hoje);
    await repositorio.gerarRecorrencias(hoje);

    final todos = await boletos();
    expect(todos.map((b) => b.vencimento), [
      DateTime(2027, 1, 31),
      DateTime(2027, 2, 28),
    ]);
    expect(todos.last.linhaDigitavel, isNull);
    expect(todos.last.valorCentavos, 11990);

    await repositorio.gerarRecorrencias(DateTime(2027, 2, 1));
    expect((await boletos()).last.vencimento, DateTime(2027, 3, 31));
  });

  test('boleto apagado não volta e repetição parada não gera', () async {
    await criarMensal(DateTime(2027, 1, 15));
    await repositorio.gerarRecorrencias(hoje);

    await repositorio.excluirBoleto((await boletos()).last.id);
    await repositorio.gerarRecorrencias(hoje);
    expect(await boletos(), hasLength(1));

    final modelo = await banco.select(banco.recorrencias).getSingle();
    await repositorio.pararRepeticao(modelo.id);
    await repositorio.gerarRecorrencias(DateTime(2027, 5, 1));
    expect(await boletos(), hasLength(1));
  });

  test('cobrança mensal copia a divisão e para quando desligada', () async {
    final ana = await criarPessoa();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Streaming',
        valorTotal: 5000,
        quantidade: 6,
        dataCompra: hoje,
        primeiroVencimento: DateTime(2027, 1, 5),
        partes: [Parte(pessoaId: ana, valor: 2500)],
        mensal: true,
      ),
    );

    await repositorio.gerarRecorrencias(hoje);
    await repositorio.gerarRecorrencias(hoje);

    var itens = await repositorio.observarCobrancas().first;
    expect(itens.map((c) => c.cobranca.vencimento), [
      DateTime(2027, 1, 5),
      DateTime(2027, 2, 5),
    ]);
    expect(itens.map((c) => c.titulo).toSet(), {'Streaming'});
    expect(itens.last.cobranca.valor, 2500);
    expect(itens.last.parcela.valor, 5000);

    await repositorio.pararCompraMensal(itens.first.compra.id);
    await repositorio.gerarRecorrencias(DateTime(2027, 6, 1));
    itens = await repositorio.observarCobrancas().first;
    expect(itens, hasLength(2));
  });

  test('planeja um aviso por dia, no horário, com o motivo certo', () async {
    final ana = await criarPessoa();
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        vencimento: DateTime(2027, 1, 20),
        responsavelId: Value(ana),
        quemArca: QuemArca.familia,
      ),
    );
    final itens = await repositorio.observarBoletos().first;
    List<Aviso> planejar(ConfigAvisos config, DateTime agora) => planejarAvisos(
      boletos: itens,
      cobrancas: const [],
      agora: agora,
      config: config,
    );

    final avisos = planejar(const ConfigAvisos(), DateTime(2027, 1, 10, 12));

    expect(avisos.first.quando, DateTime(2027, 1, 13, 9));
    expect(avisos.first.corpo, contains('falta o código'));
    expect(
      avisos.singleWhere((a) => a.quando.day == 20).corpo,
      'Avia! Luz vence hoje.',
    );
    expect(
      avisos.singleWhere((a) => a.quando.day == 21).corpo,
      'Vixe, venceu: Luz.',
    );
    expect(avisos.map((a) => a.id).toSet(), hasLength(avisos.length));
    expect(avisos.length, lessThanOrEqualTo(diasAgendados));
    expect(
      planejar(
        const ConfigAvisos(hora: 18),
        DateTime(2027, 1, 13, 17),
      ).first.quando,
      DateTime(2027, 1, 13, 18),
    );
    expect(
      planejar(const ConfigAvisos(ativos: false), DateTime(2027, 1, 10)),
      isEmpty,
    );
  });

  test(
    'avisa só nos dias escolhidos, no dia e todo dia depois de vencer',
    () async {
      await repositorio.salvarBoleto(
        BoletosCompanion.insert(
          descricao: 'Luz',
          vencimento: DateTime(2027, 1, 20),
          linhaDigitavel: const Value('123'),
          quemArca: QuemArca.eu,
        ),
      );
      final itens = await repositorio.observarBoletos().first;
      final avisos = planejarAvisos(
        boletos: itens,
        cobrancas: const [],
        agora: DateTime(2027, 1, 2),
        config: const ConfigAvisos(diasEscolhidos: [7, 2]),
      );
      expect(avisos.take(4).map((a) => (a.quando.day, a.corpo)), [
        (13, 'Avia! Luz vence em 7 dias.'),
        (18, 'Avia! Luz vence em 2 dias.'),
        (20, 'Avia! Luz vence hoje.'),
        (21, 'Vixe, venceu: Luz.'),
      ]);
    },
  );

  test('melhor dia de compra é o dia seguinte ao fechamento', () {
    expect(melhorDiaDeCompra(5), 6);
    expect(melhorDiaDeCompra(30), 31);
    expect(melhorDiaDeCompra(31), 1);
  });

  test('avisa 2 dias antes e repete todo dia até pagar', () async {
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        vencimento: DateTime(2027, 1, 20),
        linhaDigitavel: const Value('123'),
        quemArca: QuemArca.eu,
      ),
    );
    List<Aviso> planejar(List<BoletoDetalhado> itens, int diasAntes) =>
        planejarAvisos(
          boletos: itens,
          cobrancas: const [],
          agora: DateTime(2027, 1, 10),
          config: ConfigAvisos(diasAntes: diasAntes),
        );
    var itens = await repositorio.observarBoletos().first;

    final avisos = planejar(itens, 2);

    expect(avisos.first.quando, DateTime(2027, 1, 18, 9));
    expect(avisos.take(4).map((a) => a.corpo), [
      'Avia! Luz vence em 2 dias.',
      'Avia! Luz vence amanhã.',
      'Avia! Luz vence hoje.',
      'Vixe, venceu: Luz.',
    ]);
    expect(avisos.map((a) => a.quando.day).toList(), [
      for (var dia = 18; dia <= 31; dia++) dia,
      for (var dia = 1; dia <= 8; dia++) dia,
    ]);
    expect(planejar(itens, 0).first.quando, DateTime(2027, 1, 20, 9));

    await repositorio.definirPagamento(itens.single.boleto.id, hoje);
    itens = await repositorio.observarBoletos().first;
    expect(planejar(itens, 2), isEmpty);
  });

  Future<void> popular() async {
    final ana = await criarPessoa();
    await criarMensal(DateTime(2027, 1, 15));
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Geladeira',
        valorTotal: 9000,
        quantidade: 3,
        dataCompra: hoje,
        primeiroVencimento: hoje,
        partes: [Parte(pessoaId: ana, valor: 9000)],
      ),
    );
    final cobranca = (await banco.select(banco.cobrancas).get()).first;
    await repositorio.receberSaldo(cobranca.id, hoje);
    await repositorio.salvarChave(
      apelido: 'Principal',
      tipo: 'E-mail',
      chave: 'exemplo@avia.app',
      padrao: true,
    );
  }

  test('o backup restaurado fica igual ao original', () async {
    await popular();
    final original = await gerarBackup(banco, hoje);
    final outro = Banco(NativeDatabase.memory());

    await restaurarBackup(
      outro,
      lerBackup(original, versaoAtual: outro.schemaVersion),
    );

    expect(await gerarBackup(outro, hoje), original);
    await outro.close();
  });

  test('arquivo inválido é recusado e os dados são mantidos', () async {
    await popular();
    final bom = await gerarBackup(banco, hoje);
    void recusa(String texto) => expect(
      () => lerBackup(texto, versaoAtual: banco.schemaVersion),
      throwsA(isA<BackupInvalido>()),
    );

    recusa('isto não é json');
    recusa('{"app":"outro"}');
    recusa(bom.replaceFirst('"versao":${banco.schemaVersion}', '"versao":109'));
    // Zero não existe; negativo é estorno e é válido.
    recusa(bom.replaceFirst('"valorTotal":9000', '"valorTotal":0'));
    recusa(bom.replaceFirst('"ehEu":true', '"ehEu":false'));

    final orfao = lerBackup(
      bom.replaceFirst(RegExp(r'"pessoaId":\d+'), '"pessoaId":999'),
      versaoAtual: banco.schemaVersion,
    );
    await expectLater(
      restaurarBackup(banco, orfao),
      throwsA(isA<BackupInvalido>()),
    );
    expect(await gerarBackup(banco, hoje), bom);
  });
}
