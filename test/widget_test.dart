import 'package:avia/app/avia_app.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/dados/banco.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Banco banco;

  setUp(() {
    banco = Banco(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  Future<void> abrir(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bancoProvider.overrideWithValue(banco)],
        child: const AviaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fechar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await banco.close();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

  testWidgets('abre a tela inicial sem contas', (tester) async {
    await abrir(tester);

    expect(find.text('Avia!'), findsOneWidget);
    expect(find.text('Nenhuma conta cadastrada.'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('cadastra uma pessoa', (tester) async {
    await abrir(tester);

    await tester.tap(find.text('Pessoas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Nome'), 'Ana');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Sem telefone'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('cadastra um boleto com data e marca como pago', (tester) async {
    await abrir(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Conta'), 'Internet');
    await tester.enterText(campo('Valor (opcional)'), '119,90');
    await tester.tap(find.text('Toque para escolher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Vencem hoje'), findsOneWidget);
    expect(find.text('Internet'), findsOneWidget);

    await tester.tap(find.byTooltip('Marcar como pago'));
    await tester.pumpAndSettle();

    expect(find.text('Internet'), findsNothing);
    expect(find.text('Nada para resolver nos próximos dias.'), findsOneWidget);
    expect((await banco.select(banco.boletos).getSingle()).pagoEm, isNotNull);

    await fechar(tester);
  });

  testWidgets('não salva boleto sem nome e sem data', (tester) async {
    await abrir(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o nome da conta'), findsOneWidget);
    expect(find.text('Escolha a data'), findsOneWidget);
    expect(await banco.select(banco.boletos).get(), isEmpty);

    await fechar(tester);
  });
}
