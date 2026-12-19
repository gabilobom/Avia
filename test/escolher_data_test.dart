import 'package:avia/telas/comum/escolher_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TextEditingValue _valor(String texto, [int? cursor]) => TextEditingValue(
  text: texto,
  selection: TextSelection.collapsed(offset: cursor ?? texto.length),
);

String _digitar(String teclas) {
  var valor = TextEditingValue.empty;
  for (final tecla in teclas.split('')) {
    valor = const FormatoDeData().formatEditUpdate(
      valor,
      _valor(valor.text + tecla),
    );
  }
  return valor.text;
}

void main() {
  test('põe as barras enquanto digita', () {
    expect(_digitar('07'), '07');
    expect(_digitar('070'), '07/0');
    expect(_digitar('07072027'), '07/07/2027');
    expect(_digitar('070720279'), '07/07/2027');
    expect(_digitar('07/07/2027'), '07/07/2027');
    expect(_digitar('7/7/2027'), '07/07/2027');
  });

  test('cola, apaga e corrige no meio', () {
    const formato = FormatoDeData();
    expect(
      formato.formatEditUpdate(TextEditingValue.empty, _valor('7/7/2027')).text,
      '07/07/2027',
    );
    // Apagar o último número leva a barra junto.
    expect(formato.formatEditUpdate(_valor('07/0'), _valor('07/')).text, '07');
    // Apagar um número do meio mantém o cursor no lugar.
    final corrigido = formato.formatEditUpdate(
      _valor('07/07/2027', 5),
      _valor('07/0/2027', 4),
    );
    expect(corrigido, _valor('07/02/027', 4));
  });

  test('lê a data e recusa dia que não existe', () {
    expect(lerData('07/07/2027'), DateTime(2027, 7, 7));
    expect(lerData('07/07/27'), DateTime(2027, 7, 7));
    expect(lerData('29/02/2028'), DateTime(2028, 2, 29));
    expect(lerData('31/02/2027'), isNull);
    expect(lerData('10/13/2027'), isNull);
    expect(lerData('07/07'), isNull);
  });

  testWidgets('digita só os números no calendário', (tester) async {
    DateTime? escolhida;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => escolhida = await escolherData(
              context,
              inicial: DateTime(2026, 12, 19),
              primeira: DateTime(2020),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('19/12/2026'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '07072027');
    await tester.pump();
    expect(find.text('07/07/2027'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(escolhida, DateTime(2027, 7, 7));
  });
}
