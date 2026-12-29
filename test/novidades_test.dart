import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/acerto.dart';
import 'package:avia/dominio/avisos.dart';
import 'package:avia/dominio/busca.dart';
import 'package:avia/dominio/fatura.dart';
import 'package:avia/dominio/resumo_da_tela.dart';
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

  test('acerto mínimo entre quem pagou e quem deve', () {
    final saldos = saldosDoGrupo([
      const Lancamento(pagador: 1, partes: {2: 3000, 3: 1000}),
      const Lancamento(pagador: 2, partes: {1: 500, 3: 500}),
      const Lancamento(pagador: 3, partes: {1: 200}),
    ]);
    expect(saldos.values.fold(0, (a, b) => a + b), 0);
    final transferencias = acertar(saldos);
    final resultado = Map.of(saldos);
    for (final t in transferencias) {
      resultado[t.de] = resultado[t.de]! + t.valor;
      resultado[t.para] = resultado[t.para]! - t.valor;
    }
    expect(resultado.values.every((v) => v == 0), isTrue);
    expect(transferencias.length, lessThanOrEqualTo(2));
  });

  test('calcula em qual fatura cai a compra', () {
    expect(
      vencimentoDaFatura(DateTime(2027, 1, 5), fechamento: 10, vencimento: 17),
      DateTime(2027, 1, 17),
    );
    expect(
      vencimentoDaFatura(DateTime(2027, 1, 10), fechamento: 10, vencimento: 17),
      DateTime(2027, 2, 17),
    );
    expect(
      vencimentoDaFatura(DateTime(2027, 1, 28), fechamento: 25, vencimento: 5),
      DateTime(2027, 3, 5),
    );
    expect(
      vencimentoDaFatura(DateTime(2027, 1, 20), fechamento: 31, vencimento: 8),
      DateTime(2027, 2, 8),
    );
  });

  test('busca por nome sem acento, pessoa e valor', () {
    expect(combina('agua', textos: ['Conta de Água']), isTrue);
    expect(combina('ana', textos: ['Luz', 'Ana']), isTrue);
    expect(combina('119,9', textos: ['Net'], valor: 11990), isTrue);
    expect(combina('500', textos: ['Net'], valor: 11990), isFalse);
    expect(combina('', textos: ['x']), isTrue);
  });

  test('salário mensal repete e gera aviso no dia', () async {
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 500000,
      data: DateTime(2027, 1, 5),
      tipo: TipoDeEntrada.salario,
      repetir: true,
    );
    await repositorio.gerarRecorrencias(hoje);
    await repositorio.gerarRecorrencias(hoje);
    final entradas = await repositorio.observarEntradas().first;
    expect(entradas.map((e) => e.data).toSet(), {
      for (var mes = 1; mes <= 13; mes++) DateTime(2027, mes, 5),
    });
    expect(
      entradas.where((e) => e.serieId != null).map((e) => e.tipo).toSet(),
      {TipoDeEntrada.salario},
    );

    final avisos = planejarAvisos(
      boletos: const [],
      cobrancas: const [],
      entradas: entradas,
      agora: hoje,
      config: const ConfigAvisos(),
    );
    expect(
      avisos.singleWhere((a) => a.quando.day == 5).corpo,
      contains('Hoje cai: Salário'),
    );
  });

  test(
    'aviso com um único item traz a ação de pagar e resumo no dia 1',
    () async {
      await repositorio.salvarBoleto(
        BoletosCompanion.insert(
          descricao: 'Luz',
          valorCentavos: const Value(10000),
          vencimento: DateTime(2027, 2, 3),
          linhaDigitavel: const Value('1'),
          quemArca: QuemArca.eu,
        ),
      );
      final boletos = await repositorio.observarBoletos().first;
      final avisos = planejarAvisos(
        boletos: boletos,
        cobrancas: const [],
        agora: hoje,
        config: const ConfigAvisos(),
      );
      final dia1 = avisos.singleWhere(
        (a) => a.quando == DateTime(2027, 2, 1, 9),
      );
      expect(dia1.corpo, contains('Mês novo: 1 conta(s) em fevereiro'));
      expect(dia1.acao, 'boleto:${boletos.single.boleto.id}');
      expect(
        avisos
            .singleWhere((a) => a.quando.day == 3 && a.quando.month == 2)
            .acao,
        'boleto:${boletos.single.boleto.id}',
      );
    },
  );

  test('reserva não deixa retirar mais do que tem', () async {
    final id = await repositorio.salvarReserva(
      nome: 'Emergência',
      meta: 100000,
    );
    await repositorio.movimentarReserva(id, 30000, hoje);
    await repositorio.movimentarReserva(id, -10000, hoje);
    await expectLater(
      repositorio.movimentarReserva(id, -20001, hoje),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    expect((await repositorio.observarReservas().first).single.saldo, 20000);
  });

  test('backup leva as tabelas novas e aceita backup antigo', () async {
    await repositorio.salvarPessoa(nome: 'Ana');
    final ana = (await banco.select(banco.pessoas).get()).last.id;
    final grupo = await repositorio.salvarGrupo(
      nome: 'Praia',
      cotasPorPessoa: {ana: 1},
    );
    await repositorio.registrarPagamentoDeGrupo(
      grupoId: grupo,
      pagadorId: ana,
      descricao: 'Almoço',
      valor: 1000,
      data: hoje,
      partes: {ana: 1000},
    );
    final reserva = await repositorio.salvarReserva(nome: 'Viagem');
    await repositorio.movimentarReserva(reserva, 500, hoje);
    final casa = await repositorio.criarCategoria('Casa');
    await repositorio.definirLimite(casa, 80000);
    await repositorio.salvarEntrada(
      descricao: 'Bico',
      valor: 2000,
      data: hoje,
      tipo: TipoDeEntrada.extra,
    );
    await expectLater(
      repositorio.registrarPagamentoDeGrupo(
        grupoId: grupo,
        pagadorId: ana,
        descricao: 'x',
        valor: 1000,
        data: hoje,
        partes: {ana: 900},
      ),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );

    final copia = await gerarBackup(banco, hoje);
    final outro = Banco(NativeDatabase.memory());
    await restaurarBackup(
      outro,
      lerBackup(copia, versaoAtual: outro.schemaVersion),
    );
    expect(await gerarBackup(outro, hoje), copia);
    await outro.close();

    final antigo = copia
        .replaceFirst('"versao":${banco.schemaVersion}', '"versao":5')
        .replaceFirst(RegExp(r'"reservas":\[[^\]]*\],'), '')
        .replaceFirst(RegExp(r'"movimentosDeReserva":\[[^\]]*\],'), '')
        .replaceFirst(RegExp(r'"pagamentosDeGrupo":\[[^\]]*\],'), '')
        .replaceFirst(RegExp(r'"partesDePagamento":\[[^\]]*\]'), '"x":[]')
        .replaceAll(RegExp(r',"tipo":"extra","repetir":false'), '');
    final lido = lerBackup(antigo, versaoAtual: 6);
    expect(lido.reservas, isEmpty);
    expect(lido.entradas.single.tipo, TipoDeEntrada.outro);
  });

  test('resumo da tela esconde valores com o bloqueio ligado', () async {
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Gás',
        valorCentavos: const Value(9000),
        vencimento: hoje,
        quemArca: QuemArca.eu,
      ),
    );
    final boletos = await repositorio.observarBoletos().first;
    final aberto = resumoDaTela(
      boletos: boletos,
      cobrancas: const [],
      hoje: hoje,
      ocultarValores: false,
    );
    final oculto = resumoDaTela(
      boletos: boletos,
      cobrancas: const [],
      hoje: hoje,
      ocultarValores: true,
    );
    expect(aberto.titulo, contains('90,00'));
    expect(aberto.proximas, contains('\tGás\tR\$'));
    expect(oculto.proximas, isEmpty);
    expect(oculto.titulo, '1 conta(s) vencem hoje');
    expect(oculto.detalhe, isNot(contains('R\$')));
  });
}
