import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/recorrencia.dart';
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

  test('calcula as próximas ocorrências de cada frequência', () {
    expect(ocorrenciasPendentes(Frequencia.diaria, '2027-01-10', hoje), [
      '2027-01-11',
      '2027-01-12',
      '2027-01-13',
    ]);
    expect(ocorrenciasPendentes(Frequencia.semanal, '2027-01-08', hoje), [
      '2027-01-15',
      '2027-01-22',
    ]);
    expect(ocorrenciasPendentes(Frequencia.mensal, '2027-01', hoje), [
      '2027-02',
    ]);
    expect(ocorrenciasPendentes(Frequencia.anual, '2026-02', hoje), [
      '2027-02',
    ]);
    expect(ocorrenciasPendentes(Frequencia.anual, '2027-01', hoje), isEmpty);
    expect(
      ocorrenciasPendentes(
        Frequencia.mensal,
        '2026-12',
        DateTime(2026, 12, 1),
        meses: 12,
      ),
      [for (var m = 1; m <= 12; m++) '2027-${'$m'.padLeft(2, '0')}'],
    );
    expect(
      dataDaOcorrencia(Frequencia.semanal, '2027-01-15', 3),
      DateTime(2027, 1, 15),
    );
    expect(
      dataDaOcorrencia(Frequencia.anual, '2027-02', 31),
      DateTime(2027, 2, 28),
    );
  });

  Future<int> boletoQueRepete(Frequencia frequencia) =>
      repositorio.salvarBoleto(
        BoletosCompanion(
          descricao: const Value('Diarista'),
          vencimento: Value(DateTime(2027, 1, 8)),
          quemArca: const Value(QuemArca.eu),
        ),
        repetirTodoMes: true,
        hoje: hoje,
        frequencia: frequencia,
      );

  test('boleto semanal gera as próximas semanas', () async {
    await boletoQueRepete(Frequencia.semanal);
    await repositorio.gerarRecorrencias(hoje);
    final datas =
        (await banco.select(banco.boletos).get())
            .map((b) => b.vencimento)
            .toList()
          ..sort();
    expect(datas, [
      DateTime(2027, 1, 8),
      DateTime(2027, 1, 15),
      DateTime(2027, 1, 22),
    ]);
  });

  Future<List<DateTime>> vencimentos() async =>
      (await banco.select(banco.boletos).get())
          .map((b) => b.vencimento)
          .toList()
        ..sort();

  test('semanal com fim cria todas de uma vez e para', () async {
    final id = await repositorio.salvarBoleto(
      BoletosCompanion(
        descricao: const Value('Liliane'),
        valorCentavos: const Value(15000),
        vencimento: Value(DateTime(2027, 1, 3)),
        quemArca: const Value(QuemArca.eu),
      ),
      repetirTodoMes: true,
      hoje: hoje,
      frequencia: Frequencia.semanal,
      vezes: 6,
    );
    await repositorio.gerarRecorrencias(hoje);
    final esperado = [for (var i = 0; i < 6; i++) DateTime(2027, 1, 3 + 7 * i)];
    expect(await vencimentos(), esperado);
    // Meses depois nenhuma outra nasce.
    await repositorio.gerarRecorrencias(DateTime(2027, 6, 1));
    expect(await vencimentos(), esperado);

    // Mudar o valor numa pode valer para as seguintes, menos a já paga.
    final todos = await banco.select(banco.boletos).get();
    final paga = todos.singleWhere((b) => b.vencimento.day == 10);
    await repositorio.definirPagamento(paga.id, hoje);
    await repositorio.salvarBoleto(
      const BoletosCompanion(valorCentavos: Value(18000)),
      id: id,
    );
    await repositorio.atualizarProximosBoletos(id);
    final depois = await banco.select(banco.boletos).get();
    expect(depois.where((b) => b.valorCentavos == 15000).single.id, paga.id);
  });

  test('pôr fim numa repetição que já andava tira só o que sobra', () async {
    final id = await boletoQueRepete(Frequencia.semanal);
    await repositorio.gerarRecorrencias(hoje);
    await repositorio.salvarBoleto(
      const BoletosCompanion(descricao: Value('Diarista')),
      id: id,
      repetirTodoMes: true,
      hoje: hoje,
      frequencia: Frequencia.semanal,
      vezes: 2,
    );
    await repositorio.gerarRecorrencias(DateTime(2027, 3, 1));
    expect(await vencimentos(), [DateTime(2027, 1, 8), DateTime(2027, 1, 15)]);
  });

  test('mensal no dia 31 com fim respeita os meses curtos', () async {
    await repositorio.salvarBoleto(
      BoletosCompanion(
        descricao: const Value('Aluguel'),
        vencimento: Value(DateTime(2027, 1, 31)),
        quemArca: const Value(QuemArca.eu),
      ),
      repetirTodoMes: true,
      hoje: hoje,
      vezes: 3,
    );
    expect(await vencimentos(), [
      DateTime(2027, 1, 31),
      DateTime(2027, 2, 28),
      DateTime(2027, 3, 31),
    ]);
  });

  test('trocar a frequência refaz as próximas', () async {
    final id = await boletoQueRepete(Frequencia.mensal);
    await repositorio.gerarRecorrencias(hoje);
    expect(await banco.select(banco.boletos).get(), hasLength(2));

    await repositorio.salvarBoleto(
      const BoletosCompanion(descricao: Value('Diarista')),
      id: id,
      repetirTodoMes: true,
      hoje: hoje,
      frequencia: Frequencia.semanal,
    );
    await repositorio.gerarRecorrencias(hoje);
    final boletos = await banco.select(banco.boletos).get();
    expect(boletos.map((b) => b.vencimento.day).toSet(), {8, 15, 22});
    expect(
      (await banco.select(banco.recorrencias).getSingle()).frequencia,
      Frequencia.semanal,
    );
  });

  test('apaga este e os próximos ou a repetição inteira', () async {
    await boletoQueRepete(Frequencia.semanal);
    await repositorio.gerarRecorrencias(hoje);
    final serie = (await banco.select(banco.recorrencias).getSingle()).id;

    await repositorio.excluirSerie(serie, aPartirDe: DateTime(2027, 1, 15));
    expect(await banco.select(banco.boletos).get(), hasLength(1));
    expect((await banco.select(banco.recorrencias).getSingle()).ativa, isFalse);

    await repositorio.excluirSerie(serie);
    expect(await banco.select(banco.boletos).get(), isEmpty);
    expect(await banco.select(banco.recorrencias).get(), isEmpty);
  });

  test('entrada semanal repete e pode ser apagada inteira', () async {
    await repositorio.salvarEntrada(
      descricao: 'Feira',
      valor: 5000,
      data: DateTime(2027, 1, 9),
      repetir: true,
      frequencia: Frequencia.semanal,
    );
    await repositorio.gerarRecorrencias(hoje);
    final entradas = await banco.select(banco.entradas).get();
    expect(entradas.map((e) => e.data.day).toList()..sort(), [9, 16, 23]);

    final serie = entradas.firstWhere((e) => e.repetir).id;
    await repositorio.excluirSerieDeEntradas(serie);
    expect(await banco.select(banco.entradas).get(), isEmpty);
  });

  test(
    'salário entra no ano seguinte e aumento vale para as próximas',
    () async {
      final dezembro = DateTime(2026, 12, 1);
      await repositorio.salvarEntrada(
        descricao: 'Salário',
        valor: 500000,
        data: DateTime(2026, 11, 5),
        tipo: TipoDeEntrada.salario,
        repetir: true,
        frequencia: Frequencia.mensal,
      );
      await repositorio.gerarRecorrencias(dezembro);
      final entradas = await banco.select(banco.entradas).get();
      expect(entradas, hasLength(14));
      expect(entradas.any((e) => e.data == DateTime(2027, 11, 5)), isTrue);

      final serie = entradas.firstWhere((e) => e.repetir).id;
      await repositorio.atualizarProximasEntradas(
        serieId: serie,
        aPartirDe: DateTime(2027, 3, 5),
        descricao: 'Salário',
        valor: 600000,
        tipo: TipoDeEntrada.salario,
      );
      final depois = await banco.select(banco.entradas).get();
      int valorEm(int ano, int mes) =>
          depois.firstWhere((e) => e.data == DateTime(ano, mes, 5)).valor;
      expect(valorEm(2027, 2), 500000);
      expect(valorEm(2027, 3), 600000);
      expect(valorEm(2027, 11), 600000);
    },
  );

  test('pessoa guarda a chave Pix', () async {
    await repositorio.salvarPessoa(nome: 'Ana', chavePix: 'ana@exemplo.com');
    final ana = (await banco.select(banco.pessoas).get()).firstWhere(
      (p) => p.nome == 'Ana',
    );
    expect(ana.chavePix, 'ana@exemplo.com');
  });
}
