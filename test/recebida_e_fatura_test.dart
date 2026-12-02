import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/avisos.dart';
import 'package:avia/dominio/resumo.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  test('entrada marcada como recebida sai do a receber do mês', () async {
    final hoje = DateTime(2027, 1, 10);
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 500000,
      data: DateTime(2027, 1, 5),
      tipo: TipoDeEntrada.salario,
    );
    var entradas = await banco.select(banco.entradas).get();
    expect(entradas.single.recebidoEm, isNull);
    expect(
      montarResumo(
        hoje: hoje,
        boletos: const [],
        cobrancas: const [],
        entradas: entradas,
      ).aReceberNoMes,
      500000,
    );

    await repositorio.marcarEntradaRecebida(entradas.single.id, hoje);
    entradas = await banco.select(banco.entradas).get();
    expect(entradas.single.recebidoEm, hoje);
    expect(
      montarResumo(
        hoje: hoje,
        boletos: const [],
        cobrancas: const [],
        entradas: entradas,
      ).aReceberNoMes,
      0,
    );

    await repositorio.marcarEntradaRecebida(entradas.single.id, null);
    expect(
      (await banco.select(banco.entradas).get()).single.recebidoEm,
      isNull,
    );
  });

  test('avisa 3 dias antes do fechamento da fatura e no dia', () async {
    final id = await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank',
        fechamento: 20,
        vencimento: 28,
      ),
    );
    expect(id, isPositive);
    final cartoes = await banco.select(banco.cartoesDeCredito).get();
    final avisos = planejarAvisos(
      boletos: const [],
      cobrancas: const [],
      cartoes: cartoes,
      agora: DateTime(2027, 1, 15, 8),
      config: const ConfigAvisos(),
    );
    final porDia = {for (final a in avisos) a.quando.day: a.corpo};
    expect(porDia[17], contains('fecha em 3 dias'));
    expect(porDia[20], contains('fecha hoje'));
    expect(porDia.length, 2 + (porDia.containsKey(17) ? 0 : 0));
  });
}
