import 'package:avia/app/avia_app.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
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

  Future<void> abrir(WidgetTester tester, {List<Uri>? links}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bancoProvider.overrideWithValue(banco),
          abrirLinkProvider.overrideWithValue((link) async {
            links?.add(link);
            return true;
          }),
        ],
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

  testWidgets('preenche pelo código, envia e marca como repassada', (
    tester,
  ) async {
    final links = <Uri>[];
    await abrir(tester, links: links);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Conta'), 'Energia');
    await tester.enterText(
      campo('Código de barras ou linha digitável'),
      '846700000017 435900240209 024050002435 842210108119',
    );
    await tester.pumpAndSettle();

    expect(find.text('143,59'), findsOneWidget);

    await tester.tap(find.text('Toque para escolher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Enviar no WhatsApp'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2. Enviar só o código'));
    await tester.pumpAndSettle();

    expect(
      links.single.queryParameters['text'],
      '846700000017435900240209024050002435842210108119',
    );

    await tester.tap(find.text('Enviei'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Repassada'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('parcela uma compra, cobra o mês e envia a chave Pix', (
    tester,
  ) async {
    final links = <Uri>[];
    await abrir(tester, links: links);
    final repositorio = Repositorio(banco);
    await repositorio.salvarPessoa(nome: 'Ana', telefone: '85999990000');
    await repositorio.salvarChave(
      apelido: 'Principal',
      tipo: 'E-mail',
      chave: 'teste@exemplo.com',
      padrao: true,
    );

    Future<void> tocar(Finder alvo) async {
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    await tocar(find.text('Cobranças'));
    await tocar(find.byType(FloatingActionButton));
    await tester.enterText(campo('O que foi comprado'), 'Geladeira');
    await tester.enterText(campo('Valor total'), '600,00');
    await tester.enterText(campo('Parcelas'), '6');
    await tocar(find.text('Toque para escolher'));
    await tocar(find.text('OK'));
    await tocar(find.text('Ana'));
    await tocar(find.text('Salvar'));

    expect(await banco.select(banco.cobrancas).get(), hasLength(6));
    expect(find.text('Ana · Geladeira (1/6)'), findsOneWidget);

    await tocar(find.byTooltip('Cobrar no WhatsApp').first);
    await tocar(find.text('1. Enviar cobrança'));
    await tocar(find.text('Enviei'));
    await tocar(find.text('2. Enviar só a chave Pix'));

    expect(links.first.path, '/5585999990000');
    expect(links.first.queryParameters['text'], contains('Geladeira (1/6)'));
    expect(
      links.first.queryParameters['text'],
      isNot(contains('Geladeira (2/6)')),
    );
    expect(links.last.queryParameters['text'], 'teste@exemplo.com');
    final enviadas = (await banco.select(banco.cobrancas).get()).where(
      (c) => c.enviadaEm != null,
    );
    expect(enviadas, hasLength(1));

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
