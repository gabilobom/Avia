import 'package:avia/app/provedores.dart';
import 'package:avia/core/datas.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/telas/cobrancas/acoes_da_compra.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;

  setUp(() {
    banco = Banco(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    repositorio = Repositorio(banco);
  });

  // Assinatura toda minha no cartão: não tem cobrança, então a única porta
  // para mexer nela é a compra na fatura.
  Future<Compra> assinatura() async {
    final hoje = DateTime.now();
    final cartao = await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank',
        fechamento: 5,
        vencimento: 12,
      ),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Streaming',
        valorTotal: 3990,
        quantidade: 1,
        dataCompra: hoje,
        primeiroVencimento: hoje,
        partes: const [],
        cartaoId: cartao,
        mensal: true,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);
    return banco.select(banco.compras).getSingle();
  }

  Future<void> abrirAcoes(WidgetTester tester, Compra compra) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bancoProvider.overrideWithValue(banco)],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => abrirAcoesDaCompra(context, ref, compra),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  Future<void> fechar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await banco.close();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('para a assinatura que é só minha', (tester) async {
    final compra = await tester.runAsync(assinatura);
    await abrirAcoes(tester, compra!);

    await tester.tap(find.text('Parar de repetir todo mês'));
    await tester.pumpAndSettle();

    final depois = await tester.runAsync(
      () => banco.select(banco.compras).getSingle(),
    );
    expect(depois!.mensal, isFalse);
    expect(find.text('Não entra mais nas próximas faturas'), findsOneWidget);
    await fechar(tester);
  });

  testWidgets('exclui a compra só minha e a fatura sai junto', (tester) async {
    final compra = await tester.runAsync(assinatura);
    expect(
      await tester.runAsync(() => banco.select(banco.boletos).get()),
      isNotEmpty,
    );
    await abrirAcoes(tester, compra!);

    await tester.tap(find.text('Excluir compra'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(
      await tester.runAsync(() => banco.select(banco.compras).get()),
      isEmpty,
    );
    // Fatura aberta que ficou sem compra é recalculada e sai da lista.
    expect(
      await tester.runAsync(() => banco.select(banco.boletos).get()),
      isEmpty,
    );
    await fechar(tester);
  });
  testWidgets('estorna a compra e a fatura abate o crédito', (tester) async {
    final compra = await tester.runAsync(assinatura);
    await abrirAcoes(tester, compra!);

    await tester.tap(find.text('Estornar ou devolver'));
    await tester.pumpAndSettle();
    // O valor já vem preenchido com o total da compra.
    await tester.enterText(find.byType(TextField), '10,00');
    await tester.tap(find.text('Lançar crédito'));
    await tester.pumpAndSettle();

    final compras = await tester.runAsync(
      () => banco.select(banco.compras).get(),
    );
    expect(compras!.map((c) => c.valorTotal), containsAll([3990, -1000]));
    final fatura = await tester.runAsync(
      () => banco.select(banco.boletos).get(),
    );
    // A assinatura já gerou o mês seguinte: o crédito vai na fatura de agora.
    final deAgora = fatura!.firstWhere(
      (b) => b.competencia == competenciaDe(DateTime.now()),
    );
    expect(deAgora.valorCentavos, 2990);
    await fechar(tester);
  });
}
