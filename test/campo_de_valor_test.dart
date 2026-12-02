import 'package:avia/core/dinheiro.dart';
import 'package:avia/telas/comum/campo_de_valor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String digitar(String texto) {
    var valor = TextEditingValue.empty;
    final formato = FormatoDeValor();
    for (final letra in texto.split('')) {
      final novo = valor.text + letra;
      valor = formato.formatEditUpdate(
        valor,
        TextEditingValue(
          text: novo,
          selection: TextSelection.collapsed(offset: novo.length),
        ),
      );
    }
    return valor.text;
  }

  test('campo valor usa vírgula nos centavos e recusa letras', () {
    expect(digitar('123,45'), '123,45');
    expect(digitar('123.45'), '123,45');
    expect(digitar('12a3b'), '123');
    expect(digitar('1,2,3'), '1,23');
    expect(digitar('10,999'), '10,99');
    expect(digitar(',5'), '0,5');
    expect(digitar('R\$ 50'), '50');
    expect(digitar('1.234,56'), '1,23');
    expect(lerCentavos(digitar('1234,56')), 123456);
    expect(digitar('1234,56'), '1.234,56');
    expect(digitar('1234567'), '1.234.567');
    expect(digitar('1234.5'), '1.234,5');
  });

  test('apagar um ponto de milhar apaga o dígito antes dele', () {
    final formato = FormatoDeValor();
    final resultado = formato.formatEditUpdate(
      const TextEditingValue(
        text: '1.234',
        selection: TextSelection.collapsed(offset: 2),
      ),
      const TextEditingValue(
        text: '1234',
        selection: TextSelection.collapsed(offset: 1),
      ),
    );
    expect(resultado.text, '234');

    expect(lerCentavos(digitar('99,9')), 9990);
  });
}
