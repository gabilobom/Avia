import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/avisos.dart';
import 'package:avia/dominio/contas.dart';
import 'package:avia/dominio/indices.dart';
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

  test('resgate no mesmo dia do valor informado não vira lucro', () async {
    final id = await cdb();
    await repositorio.salvarInvestimento(
      InvestimentosCompanion(
        valorAtual: const Value(110000),
        atualizadoEm: Value(hoje),
      ),
      id: id,
    );
    Future<void> mover(int valor) => repositorio.movimentarInvestimento(
      investimentoId: id,
      valor: valor,
      data: hoje,
    );
    await mover(-50000);
    var p = await posicao(id);
    expect(p.atual, 60000);
    expect(p.ganho, 10000);
    // Parte do ganho já foi tributada: sem conta honesta de IR.
    expect(p.irEstimado, isNull);

    await mover(20000);
    p = await posicao(id);
    expect(p.atual, 80000);
    expect(p.ganho, 10000);

    // Apagar o resgate devolve o valor.
    final movimentos = await repositorio
        .observarMovimentosDeInvestimento()
        .first;
    await repositorio.excluirMovimentoDeInvestimento(
      movimentos.singleWhere((m) => m.valor < 0).id,
    );
    expect((await posicao(id)).atual, 130000);
  });

  test('movimento depois do valor informado entra no valor de hoje', () async {
    final id = await cdb();
    await repositorio.salvarInvestimento(
      InvestimentosCompanion(
        valorAtual: const Value(110000),
        atualizadoEm: Value(DateTime(2026, 12, 1)),
      ),
      id: id,
    );
    await repositorio.movimentarInvestimento(
      investimentoId: id,
      valor: 50000,
      data: hoje,
    );
    final p = await posicao(id);
    expect(p.atual, 160000);
    expect(p.ganho, 10000);
  });

  test('resgatar tudo com o rendimento encerra e guarda o ganho', () async {
    final id = await cdb(atual: 110000);
    await repositorio.movimentarInvestimento(
      investimentoId: id,
      valor: -108000,
      data: hoje,
      tudo: true,
    );
    final p = await posicao(id);
    expect(p.encerrado, isTrue);
    expect(p.atual, 0);
    expect(p.aplicado, 0);
    expect(p.ganho, 8000);
  });

  test('não resgata de onde nada foi aplicado', () async {
    final id = await cdb(aplicado: 0);
    await expectLater(
      () => repositorio.movimentarInvestimento(
        investimentoId: id,
        valor: -1,
        data: hoje,
      ),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
  });

  group('estimativa pelos índices', () {
    SerieDeTaxas serie(Map<DateTime, double> taxas) =>
        SerieDeTaxas(desde: DateTime(2026), taxas: taxas);
    final tresDias = serie({
      DateTime(2026, 12, 11): 1,
      DateTime(2026, 12, 14): 1,
      DateTime(2026, 12, 15): 1,
    });

    Future<PosicaoDoInvestimento> com(int id, Indices indices) async =>
        posicaoDoInvestimento(
          (await repositorio.observarInvestimentos().first).singleWhere(
            (i) => i.id == id,
          ),
          await repositorio.observarMovimentosDeInvestimento().first,
          hoje,
          indices: indices,
        );

    test('rende o percentual do CDI a cada dia útil', () async {
      final id = await cdb(
        aplicado: 10000000,
        aplicadoEm: DateTime(2026, 12, 11),
      );
      final p = await com(id, {SerieDoBc.cdi: tresDias});
      // 110% de 1% ao dia, três dias: 1,011³.
      expect(p.atual, 10333643);
      expect(p.estimado, isTrue);
      // Sem índice não inventa.
      expect((await com(id, const {})).estimado, isFalse);
      expect((await com(id, const {})).atual, 10000000);
    });

    test('parte do valor informado e para no vencimento', () async {
      final id = await cdb(
        taxa: 10000,
        aplicadoEm: DateTime(2026, 12, 1),
        vencimento: DateTime(2026, 12, 15),
      );
      await repositorio.salvarInvestimento(
        InvestimentosCompanion(
          valorAtual: const Value(200000),
          atualizadoEm: Value(DateTime(2026, 12, 14)),
        ),
        id: id,
      );
      // Só o dia 14 rende: o 11 já está no valor e o 15 é o vencimento.
      expect((await com(id, {SerieDoBc.cdi: tresDias})).atual, 202000);
    });

    test('série que não chega até a aplicação não serve', () async {
      final id = await cdb(aplicadoEm: DateTime(2025, 6, 1));
      expect((await com(id, {SerieDoBc.cdi: tresDias})).estimado, isFalse);
    });

    test('IPCA entra proporcional aos dias do mês', () async {
      final id = await cdb(
        indexador: Indexador.ipca,
        taxa: 0,
        aplicado: 100000,
        aplicadoEm: DateTime(2026, 11, 1),
      );
      final p = await com(id, {
        SerieDoBc.ipca: serie({DateTime(2026, 11): 2}),
      });
      expect(p.atual, 102000);
    });

    test('prefixado estima sem índice nenhum', () async {
      final id = await cdb(
        indexador: Indexador.prefixado,
        taxa: 1000,
        aplicadoEm: DateTime(2025, 12, 16),
      );
      expect((await com(id, const {})).atual, 110000);
    });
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

  group('avisos', () {
    Future<List<Aviso>> planejar() async => planejarAvisos(
      boletos: const [],
      cobrancas: const [],
      agora: DateTime(2026, 12, 16, 8),
      config: const ConfigAvisos(),
      investimentos: await repositorio.observarInvestimentos().first,
      movimentosDeInvestimento: await repositorio
          .observarMovimentosDeInvestimento()
          .first,
    );

    test('avisa 7 dias, 1 dia e no dia do vencimento', () async {
      await cdb(vencimento: DateTime(2026, 12, 23));
      final avisos = await planejar();
      String corpoEm(int dia) =>
          avisos.singleWhere((a) => a.quando.day == dia).corpo;
      expect(corpoEm(16), contains('CDB Banco X vence em 7 dias'));
      expect(corpoEm(22), contains('vence amanhã'));
      expect(corpoEm(23), contains('vence hoje'));
      expect(avisos.where((a) => a.quando.day == 24), isEmpty);
    });

    test('avisa quando a carência acaba', () async {
      final id = await cdb(vencimento: DateTime(2027, 6, 1));
      await repositorio.salvarInvestimento(
        InvestimentosCompanion(carenciaAte: Value(DateTime(2026, 12, 20))),
        id: id,
      );
      final avisos = await planejar();
      expect(
        avisos.singleWhere((a) => a.quando.day == 20).corpo,
        contains('já pode ser resgatado'),
      );
    });

    test('resgatado por inteiro não avisa', () async {
      final id = await cdb(vencimento: DateTime(2026, 12, 23));
      await repositorio.movimentarInvestimento(
        investimentoId: id,
        valor: -100000,
        data: hoje,
      );
      expect(await planejar(), isEmpty);
    });
  });

  group('evolução', () {
    Future<List<PeriodoDeRendimento>> evolucao({
      Passo passo = Passo.mes,
      int quantos = 12,
      DateTime? ate,
      Indices indices = const {},
    }) async => evolucaoPorPeriodo(
      passo: passo,
      quantos: quantos,
      indices: indices,
      investimentos: await repositorio.observarInvestimentos().first,
      movimentos: await repositorio.observarMovimentosDeInvestimento().first,
      valores: await repositorio.observarValoresDeInvestimento().first,
      hoje: ate ?? hoje,
    );

    Future<void> informar(int id, int valor, DateTime dia) =>
        repositorio.salvarInvestimento(
          InvestimentosCompanion(
            valorAtual: Value(valor),
            atualizadoEm: Value(dia),
          ),
          id: id,
        );

    test('cada mês mostra o que rendeu, e o acerto vem marcado', () async {
      final id = await cdb(aplicadoEm: DateTime(2026, 6, 1));
      await informar(id, 103000, DateTime(2026, 9, 1));
      await informar(id, 104000, DateTime(2026, 9, 1));
      await informar(id, 110000, DateTime(2026, 12, 1));
      final meses = await evolucao();
      expect(meses.map((p) => p.fim), [
        DateTime(2026, 6, 30),
        DateTime(2026, 7, 31),
        DateTime(2026, 8, 31),
        DateTime(2026, 9, 30),
        DateTime(2026, 10, 31),
        DateTime(2026, 11, 30),
        hoje,
      ]);
      // O aporte não é rendimento, e cada mês conta só o dele.
      expect(meses.map((p) => p.rendeu), [0, 0, 0, 4000, 0, 0, 6000]);
      expect(meses.first.movimentado, 100000);
      expect(meses[3].ajustado, isTrue);
      expect(meses[4].ajustado, isFalse);
      expect(meses[3].percentual, closeTo(0.04, 1e-9));
      expect(meses.last.ganho, 10000);
      expect((await evolucao(passo: Passo.ano)).single.rendeu, 10000);
    });

    test('por dia, o que rende na sexta aparece na segunda', () async {
      await cdb(
        aplicado: 1000000,
        taxa: 10000,
        aplicadoEm: DateTime(2026, 12, 10),
      );
      final dias = await evolucao(
        passo: Passo.dia,
        quantos: 3,
        ate: DateTime(2026, 12, 15),
        indices: {
          SerieDoBc.cdi: SerieDeTaxas(
            desde: DateTime(2026),
            taxas: {
              DateTime(2026, 12, 10): 1,
              DateTime(2026, 12, 11): 1,
              DateTime(2026, 12, 14): 1,
            },
          ),
        },
      );
      expect(dias.map((p) => p.fim.day), [11, 14, 15]);
      expect(dias.map((p) => p.rendeu), [10000, 10100, 10201]);
    });

    test('aporte e resgate depois do valor não viram rendimento', () async {
      final id = await cdb(aplicadoEm: DateTime(2026, 6, 1));
      await informar(id, 105000, DateTime(2026, 8, 1));
      await repositorio.movimentarInvestimento(
        investimentoId: id,
        valor: 50000,
        data: DateTime(2026, 10, 1),
      );
      await repositorio.movimentarInvestimento(
        investimentoId: id,
        valor: -20000,
        data: DateTime(2026, 11, 1),
      );
      final ultimo = (await evolucao()).last;
      expect(ultimo.aplicado, 130000);
      expect(ultimo.valor, 135000);
      expect(ultimo.ganho, 5000);
    });

    test('soma vários investimentos', () async {
      final a = await cdb(aplicadoEm: DateTime(2026, 6, 1), atual: 110000);
      expect(a, isNonZero);
      await cdb(aplicado: 50000, aplicadoEm: DateTime(2026, 6, 1));
      final ultimo = (await evolucao()).last;
      expect(ultimo.aplicado, 150000);
      expect(ultimo.valor, 160000);
    });

    test('backup leva os valores informados', () async {
      final id = await cdb();
      await informar(id, 108000, DateTime(2026, 11, 1));
      final copia = await gerarBackup(banco, hoje);
      final outro = Banco(NativeDatabase.memory());
      addTearDown(outro.close);
      await restaurarBackup(
        outro,
        lerBackup(copia, versaoAtual: outro.schemaVersion),
      );
      expect(
        (await outro.select(outro.valoresDeInvestimento).getSingle()).valor,
        108000,
      );
    });
  });

  test('cofrinho rende como o CDB e não para na data da meta', () async {
    final taxas = {
      SerieDoBc.cdi: SerieDeTaxas(
        desde: DateTime(2026),
        taxas: {
          DateTime(2026, 12, 11): 1,
          DateTime(2026, 12, 14): 1,
          DateTime(2026, 12, 15): 1,
        },
      ),
    };
    final id = await cdb(
      taxa: 10000,
      aplicadoEm: DateTime(2026, 12, 11),
      vencimento: DateTime(2026, 12, 14),
    );
    Future<PosicaoDoInvestimento> agora() async => posicaoDoInvestimento(
      (await repositorio.observarInvestimentos().first).single,
      await repositorio.observarMovimentosDeInvestimento().first,
      hoje,
      indices: taxas,
    );
    expect((await agora()).atual, 101000);
    expect((await agora()).porDiaUtil, isNull);
    await repositorio.salvarInvestimento(
      const InvestimentosCompanion(
        tipo: Value(TipoDeInvestimento.cofrinho),
        liquidezDiaria: Value(true),
      ),
      id: id,
    );
    final cofrinho = await agora();
    expect(cofrinho.atual, 103030);
    expect(cofrinho.porDiaUtil, 1030);
    expect(cofrinho.resgate, Resgate.diario);
  });

  test('corrigir a data da aplicação leva o aporte junto', () async {
    final id = await cdb(aplicadoEm: hoje);
    await repositorio.movimentarInvestimento(
      investimentoId: id,
      valor: 5000,
      data: DateTime(2026, 12, 10),
    );
    await repositorio.salvarInvestimento(
      InvestimentosCompanion(aplicadoEm: Value(DateTime(2026, 11, 3))),
      id: id,
    );
    final movimentos = await repositorio
        .observarMovimentosDeInvestimento()
        .first;
    expect(
      {for (final m in movimentos) m.valor: m.data},
      {100000: DateTime(2026, 11, 3), 5000: DateTime(2026, 12, 10)},
    );
  });

  test('atualiza o valor de vários de uma vez', () async {
    final a = await cdb();
    final b = await cdb();
    final c = await cdb();
    await repositorio.informarValores({a: 101000, b: 102000}, hoje);
    expect((await posicao(a)).atual, 101000);
    expect((await posicao(b)).atual, 102000);
    expect((await posicao(c)).atual, 100000);
    expect(await banco.select(banco.valoresDeInvestimento).get(), hasLength(2));
  });
}
