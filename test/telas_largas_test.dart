import 'package:avia/app/avia_app.dart';
import 'package:avia/app/extras.dart';
import 'package:avia/app/indices.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/app/rotina.dart';
import 'package:avia/core/datas.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/servicos/autenticacao.dart';
import 'package:avia/servicos/parcelas_compartilhadas.dart';
import 'package:avia/telas/boletos/formulario_boleto.dart';
import 'package:avia/telas/captura/secao_de_anexos.dart';
import 'package:avia/telas/comum/componentes.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' hide main;

const celular = Size(412, 900);
const tablet = Size(820, 1180);
const notebook = Size(1366, 768);

Banco bancoDeTeste() => Banco(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

Future<void> abrirEm(
  WidgetTester tester,
  Size tamanho,
  Banco banco, {
  Usuario? usuario = const Usuario(id: 'u1', email: 'ana@exemplo.com'),
  EscolhedorDeArquivo? escolherArquivo,
  CanalCompartilhado? canal,
}) async {
  SharedPreferences.setMockInitialValues({'nuvem_ativa': false});
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        autenticacaoProvider.overrideWithValue(ContaFalsa(usuario)),
        convitesProvider.overrideWithValue(ConvitesFalsos()),
        avisosProvider.overrideWithValue(AvisosFalsos()),
        arquivosProvider.overrideWithValue(ArquivosFalsos()),
        nuvemProvider.overrideWithValue(NuvemFalsa()),
        bloqueioProvider.overrideWithValue(BloqueioFalso()),
        compartilhadosProvider.overrideWithValue(CompartilhadosFalsos()),
        aparelhoProvider.overrideWithValue(AparelhoFalso()),
        fonteDeIndicesProvider.overrideWithValue(IndicesFalsos()),
        widgetDaTelaProvider.overrideWithValue(WidgetFalso()),
        bancoProvider.overrideWithValue(banco),
        if (canal != null) canalCompartilhadoProvider.overrideWithValue(canal),
        if (escolherArquivo != null)
          escolhedorDeArquivoProvider.overrideWithValue(escolherArquivo),
      ],
      child: const AviaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fecharApp(WidgetTester tester, Banco banco) async {
  await tester.pumpWidget(const SizedBox());
  await banco.close();
  await tester.pump(const Duration(seconds: 1));
}

/// Contas, pessoas, cartões e reservas inventados, o bastante para encher
/// todas as abas.
Future<void> semear(Banco banco) async {
  final repositorio = Repositorio(banco);
  final hoje = somenteDia(DateTime.now());
  for (final nome in ['Bia', 'Caio', 'Davi', 'Elisa', 'Fábio', 'Gil']) {
    await repositorio.salvarPessoa(nome: nome, telefone: '83999990000');
  }
  for (final (nome, valor, dias) in [
    ('Internet', 6123, -2),
    ('Aluguel do apartamento perto do centro', 120000, 0),
    ('Energia', 18790, 3),
    ('Água', 7410, 5),
    ('Condomínio', 35000, 12),
  ]) {
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: nome,
        valorCentavos: Value(valor),
        quemArca: QuemArca.eu,
        vencimento: somarDias(hoje, dias),
      ),
    );
  }
  for (final nome in ['Nubank', 'Inter', 'Caixa']) {
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: nome,
        fechamento: 5,
        vencimento: 12,
      ),
    );
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Conta $nome'),
    );
  }
  await repositorio.salvarReserva(nome: 'Viagem', meta: 300000);
  await repositorio.salvarEntrada(
    descricao: 'Salário',
    valor: 350000,
    data: hoje,
  );
}

void main() {
  late Banco banco;

  setUp(() => banco = bancoDeTeste());

  testWidgets('celular mantém a barra embaixo', (tester) async {
    await abrirEm(tester, celular, banco);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('celular deitado não vira tablet', (tester) async {
    await abrirEm(tester, const Size(900, 412), banco);
    expect(find.byType(NavigationBar), findsOneWidget);
    await fecharApp(tester, banco);
  });

  for (final (nome, tamanho) in [('tablet', tablet), ('notebook', notebook)]) {
    testWidgets('$nome usa o menu lateral em todas as abas', (tester) async {
      await semear(banco);
      await abrirEm(tester, tamanho, banco);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      for (final aba in ['Movimentos', 'Finanças', 'Pessoas', 'Início']) {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationRail),
            matching: find.text(aba),
          ),
        );
        await tester.pumpAndSettle();
        // Nada pode estourar a largura nem a altura.
        expect(tester.takeException(), isNull, reason: aba);
      }
      await fecharApp(tester, banco);
    });
  }

  testWidgets('notebook mostra painel e cartões lado a lado', (tester) async {
    await semear(banco);
    await abrirEm(tester, notebook, banco);
    expect(find.text('A receber no mês').hitTestable(), findsOneWidget);
    expect(find.text('Cartões').hitTestable(), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('tablet em pé também mostra os cartões ao lado', (tester) async {
    await semear(banco);
    await abrirEm(tester, tablet, banco);
    expect(find.text('A receber no mês').hitTestable(), findsOneWidget);
    expect(find.text('Cartões').hitTestable(), findsOneWidget);
    // As pessoas ficam numa linha só, que desliza.
    final chips = find.byType(ChoiceChip);
    final topos = {
      for (var i = 0; i < chips.evaluate().length; i++)
        tester.getRect(chips.at(i)).top,
    };
    expect(topos, hasLength(1));
    await fecharApp(tester, banco);
  });

  testWidgets('esconde e mostra o menu do lado', (tester) async {
    await abrirEm(tester, notebook, banco);
    await tester.tap(find.byTooltip('Esconder o menu'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byTooltip('Adicionar'), findsOneWidget);
    await tester.tap(find.byTooltip('Mostrar o menu'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('valor da conta fica à direita, junto dos botões', (
    tester,
  ) async {
    await semear(banco);
    await abrirEm(tester, celular, banco);
    await tester.tap(find.text('Movimentos'));
    await tester.pumpAndSettle();
    final cartao = find.ancestor(
      of: find.text('Aluguel do apartamento perto do centro'),
      matching: find.byType(Card),
    );
    final valor = find.descendant(
      of: cartao,
      matching: find.textContaining('1.200,00'),
    );
    expect(
      tester.getRect(cartao).right - tester.getRect(valor).right,
      lessThan(40),
    );
    await fecharApp(tester, banco);
  });

  testWidgets('formulário abre num painel e o X volta', (tester) async {
    await abrirEm(tester, notebook, banco);
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conta a pagar'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(FormularioBoleto)).width, 680);
    expect(find.byType(NavigationRail), findsOneWidget);

    // Encolher a janela não pode perder o que está sendo preenchido.
    final nome = find.byType(TextFormField).first;
    await tester.enterText(nome, '123');
    tester.view.physicalSize = celular;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(FormularioBoleto)).width, 412);
    expect(find.text('123'), findsOneWidget);

    tester.view.physicalSize = notebook;
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(FormularioBoleto), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('login não estica no notebook', (tester) async {
    await abrirEm(tester, notebook, banco, usuario: null);
    expect(find.byType(LogoAvia), findsOneWidget);
    expect(tester.getSize(find.byType(FilledButton)).width, lessThan(440));
    await fecharApp(tester, banco);
  });

  testWidgets('com mouse, as linhas do filtro de pessoas não encostam', (
    tester,
  ) async {
    await semear(banco);
    final repositorio = Repositorio(banco);
    for (final nome in ['Helena', 'Ivo', 'Joana', 'Karina', 'Lia', 'Mauro']) {
      await repositorio.salvarPessoa(nome: nome);
    }
    await abrirEm(tester, notebook, banco);
    final botoes = find.byType(ChoiceChip);
    final topos = {
      for (var i = 0; i < botoes.evaluate().length; i++)
        tester.getRect(botoes.at(i)).top,
    }.toList()..sort();
    expect(topos.length, greaterThan(1));
    expect(
      topos[1] - topos[0],
      greaterThanOrEqualTo(tester.getSize(botoes.first).height + 8),
    );
    await fecharApp(tester, banco);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
