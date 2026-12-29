import 'dart:convert';
import 'dart:typed_data';

import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/telas/boletos/formulario_boleto.dart';
import 'package:avia/telas/cartoes/tela_faturas.dart';
import 'package:avia/telas/cobrancas/formulario_fatura.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'telas_largas_test.dart' hide main;

/// PNG de um pixel.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late Banco banco;
  late (String, Uint8List)? arquivo;

  setUp(() {
    banco = bancoDeTeste();
    arquivo = ('conta.png', _png);
  });

  Future<void> abrirNovaConta(WidgetTester tester) async {
    await abrirEm(
      tester,
      const Size(412, 1400),
      banco,
      escolherArquivo: (_) async => arquivo,
    );
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conta a pagar'));
    await tester.pumpAndSettle();
  }

  Future<void> tirarFoto(WidgetTester tester) async {
    await tester.tap(find.text('Anexar foto, PDF ou comprovante'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tirar foto · conta'));
    await tester.pumpAndSettle();
  }

  testWidgets('foto entra na conta nova e é guardada ao salvar', (
    tester,
  ) async {
    await abrirNovaConta(tester);
    await tirarFoto(tester);
    expect(find.text('conta.png'), findsOneWidget);
    // Nada vai para o banco antes de salvar.
    expect(await banco.select(banco.anexos).get(), isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Conta'),
      'Energia',
    );
    await tester.tap(find.text('Toque para escolher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.byType(FormularioBoleto), findsNothing);
    final boleto = (await banco.select(banco.boletos).get()).single;
    final anexo = (await banco.select(banco.anexos).get()).single;
    expect(anexo.boletoId, boleto.id);
    expect(anexo.tipo, TipoDeAnexo.documento);
    expect(anexo.dados, _png);

    await fecharApp(tester, banco);
  });

  testWidgets('boleto da fatura é anexado ao lançar e aparece no cartão', (
    tester,
  ) async {
    final repositorio = Repositorio(banco);
    for (final nome in ['Inter', 'Neon']) {
      await repositorio.salvarCartao(
        CartoesDeCreditoCompanion.insert(
          nome: nome,
          fechamento: 5,
          vencimento: 12,
        ),
      );
    }
    await abrirEm(
      tester,
      const Size(412, 1400),
      banco,
      escolherArquivo: (_) async => arquivo,
    );
    final navegador = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navegador.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const TelaFaturas(pessoaId: null, eu: null, lancando: true),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> anexar(int qual) async {
      await tester.tap(find.text('Anexar boleto da fatura').at(qual));
      await tester.pumpAndSettle();
      await tester.tap(find.text('PDF ou arquivo · conta'));
      await tester.pumpAndSettle();
    }

    // Boleto sem total não tem onde ficar: avisa e não perde o arquivo.
    await anexar(1);
    await tester.tap(find.text('Salvar faturas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Informe o total de Neon'), findsOneWidget);
    expect(find.text('conta.png'), findsOneWidget);
    expect(await banco.select(banco.anexos).get(), isEmpty);

    await tester.enterText(find.byType(TextField).at(1), '300');
    await tester.tap(find.text('Salvar faturas'));
    await tester.pumpAndSettle();
    final fatura = (await banco.select(banco.boletos).get()).single;
    expect((await banco.select(banco.anexos).get()).single.boletoId, fatura.id);

    await tester.tap(find.text('Neon'));
    await tester.pumpAndSettle();
    expect(find.text('conta.png'), findsOneWidget);
    await anexar(0);
    expect(await banco.select(banco.anexos).get(), hasLength(2));

    // No formulário de um cartão só, o anexo também entra ao salvar.
    navegador.push(
      MaterialPageRoute<void>(builder: (_) => const FormularioFatura()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inter').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total da fatura'),
      '80',
    );
    await anexar(0);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(await banco.select(banco.anexos).get(), hasLength(3));

    await fecharApp(tester, banco);
  });

  testWidgets('remove a foto antes de salvar', (tester) async {
    await abrirNovaConta(tester);
    await tirarFoto(tester);
    await tester.tap(find.byTooltip('Remover anexo'));
    await tester.pumpAndSettle();
    expect(find.text('conta.png'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('arquivo grande demais é recusado na hora', (tester) async {
    arquivo = ('enorme.png', Uint8List(tamanhoMaximoDoAnexo + 1));
    await abrirNovaConta(tester);
    await tirarFoto(tester);
    expect(find.text('O arquivo deve ter até 5 MB.'), findsOneWidget);
    expect(find.text('enorme.png'), findsNothing);
    await fecharApp(tester, banco);
  });
}
