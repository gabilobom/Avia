import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/contas.dart';
import 'package:avia/dominio/investimentos.dart';
import 'package:avia/servicos/backup.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;
  final hoje = DateTime(2026, 12, 16);

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<int> cdb({
    int aplicado = 100000,
    int? atual,
    DateTime? aplicadoEm,
    DateTime? vencimento,
    int? contaId,
    TipoDeInvestimento tipo = TipoDeInvestimento.cdb,
    Indexador indexador = Indexador.cdi,
    int taxa = 11000,
  }) => repositorio.salvarInvestimento(
    InvestimentosCompanion(
      nome: const Value('CDB Banco X'),
      tipo: Value(tipo),
      indexador: Value(indexador),
      taxa: Value(taxa),
      aplicadoEm: Value(aplicadoEm ?? DateTime(2026, 1, 1)),
      vencimento: Value(vencimento),
      valorAtual: Value(atual),
    ),
    aporteInicial: aplicado,
    contaId: contaId,
  );

  Future<PosicaoDoInvestimento> posicao(int id) async {
    final investimento = (await repositorio.observarInvestimentos().first)
        .singleWhere((i) => i.id == id);
    return posicaoDoInvestimento(
      investimento,
      await repositorio.observarMovimentosDeInvestimento().first,
      hoje,
    );
  }

  test(
    'sem valor informado vale o que foi aplicado, sem inventar ganho',
    () async {
      final p = await posicao(await cdb());
      expect(p.aplicado, 100000);
      expect(p.atual, 100000);
      expect(p.ganho, 0);
      expect(p.irEstimado, 0);
    },
  );

  test('ganho, rentabilidade e IR regressivo pelo tempo parado', () async {
    // Aplicado em 1º/1/2026: 349 dias, faixa de 181 a 360 dias (20%).
    final p = await posicao(await cdb(atual: 110000));
    expect(p.ganho, 10000);
    expect(p.rentabilidade, closeTo(0.10, 1e-9));
    expect(p.diasAplicado, 349);
    expect(p.irEstimado, 2000);
    expect(p.liquidoEstimado, 108000);
  });

  test('aliquota cai com o tempo', () {
    expect(aliquotaDeIr(180), 0.225);
    expect(aliquotaDeIr(181), 0.20);
    expect(aliquotaDeIr(360), 0.20);
    expect(aliquotaDeIr(361), 0.175);
    expect(aliquotaDeIr(720), 0.175);
    expect(aliquotaDeIr(721), 0.15);
  });

  test('LCI é isenta e fundo não tem estimativa', () async {
    final lci = await posicao(
      await cdb(atual: 110000, tipo: TipoDeInvestimento.lci),
    );
    expect(lci.irEstimado, 0);
    final fundo = await posicao(
      await cdb(atual: 110000, tipo: TipoDeInvestimento.fundo),
    );
    expect(fundo.irEstimado, isNull);
    expect(fundo.liquidoEstimado, isNull);
  });

  test('prefixado projeta o valor no vencimento', () async {
    final p = await posicao(
      await cdb(
        indexador: Indexador.prefixado,
        taxa: 1200,
        aplicadoEm: DateTime(2026, 1, 1),
        vencimento: DateTime(2027, 1, 1),
      ),
    );
    expect(p.projecaoNoVencimento, 112000);
    final cdi = await posicao(await cdb(vencimento: DateTime(2027, 1, 1)));
    expect(cdi.projecaoNoVencimento, isNull);
  });

  test('situação do resgate: carência, liberado e vencido', () async {
    final id = await cdb(vencimento: DateTime(2027, 6, 1));
    await repositorio.salvarInvestimento(
      InvestimentosCompanion(carenciaAte: Value(DateTime(2027, 1, 1))),
      id: id,
    );
    expect((await posicao(id)).resgate, Resgate.naCarencia);
    await repositorio.salvarInvestimento(
      InvestimentosCompanion(carenciaAte: Value(DateTime(2026, 6, 1))),
      id: id,
    );
    expect((await posicao(id)).resgate, Resgate.liberado);
    await repositorio.salvarInvestimento(
      InvestimentosCompanion(vencimento: Value(DateTime(2026, 12, 16))),
      id: id,
    );
    expect((await posicao(id)).resgate, Resgate.vencido);
  });

  test('textos de taxa e prazo', () async {
    final id = await cdb();
    final investimento =
        (await repositorio.observarInvestimentos().first).single;
    expect(rotuloDaTaxa(investimento), '110% do CDI');
    expect(id, investimento.id);
    expect(prazoPorExtenso(0), 'hoje');
    expect(prazoPorExtenso(12), 'em 12 dias');
    expect(prazoPorExtenso(-3), 'há 3 dias');
    expect(prazoPorExtenso(425), 'em 1 ano e 2 meses');
  });

  test('aporte e resgate mexem no aplicado e no saldo da conta', () async {
    final conta = await repositorio.salvarContaBancaria(
      const ContasBancariasCompanion(
        nome: Value('Nubank'),
        saldoInicial: Value(500000),
      ),
    );
    final id = await cdb(aplicado: 100000, contaId: conta);
    await repositorio.movimentarInvestimento(
      investimentoId: id,
      valor: 50000,
      data: hoje,
      contaId: conta,
    );
    await repositorio.movimentarInvestimento(
      investimentoId: id,
      valor: -30000,
      data: hoje,
      contaId: conta,
    );
    expect((await posicao(id)).aplicado, 120000);

    Future<int> saldo() async => saldoDaConta(
      conta: (await repositorio.observarContasBancarias().first).single,
      entradas: const [],
      boletos: const [],
      parcelas: const [],
      investimentos: await repositorio.observarMovimentosDeInvestimento().first,
    ).saldo;
    // R$ 5.000 - 1.000 - 500 + 300
    expect(await saldo(), 380000);

    final movimentos = await repositorio
        .observarMovimentosDeInvestimento()
        .first;
    await repositorio.excluirMovimentoDeInvestimento(
      movimentos.firstWhere((m) => m.valor == 50000).id,
    );
    expect(await saldo(), 430000);
  });

  test('não resgata mais do que está aplicado', () async {
    final id = await cdb(aplicado: 100000);
    expect(
      () => repositorio.movimentarInvestimento(
        investimentoId: id,
        valor: -100001,
        data: hoje,
      ),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    expect((await posicao(id)).aplicado, 100000);
  });

  test('excluir o investimento leva os movimentos junto', () async {
    final id = await cdb();
    await repositorio.excluirInvestimento(id);
    expect(await repositorio.observarInvestimentos().first, isEmpty);
    expect(await repositorio.observarMovimentosDeInvestimento().first, isEmpty);
  });

  test('backup leva e traz os investimentos', () async {
    final id = await cdb(atual: 110000);
    final copia = await gerarBackup(banco, hoje);
    final outro = Banco(NativeDatabase.memory());
    addTearDown(outro.close);
    await outro.select(outro.pessoas).get();
    await restaurarBackup(
      outro,
      lerBackup(copia, versaoAtual: outro.schemaVersion),
    );
    final restaurado = await outro.select(outro.investimentos).getSingle();
    expect(restaurado.id, id);
    expect(restaurado.valorAtual, 110000);
    expect(restaurado.tipo, TipoDeInvestimento.cdb);
    expect(
      await outro.select(outro.movimentosDeInvestimento).get(),
      hasLength(1),
    );
  });
}
