import 'package:flutter/services.dart';

const tecladoDeValor = TextInputType.numberWithOptions(decimal: true);

final formatoDeValor = <TextInputFormatter>[FormatoDeValor()];

class FormatoDeValor extends TextInputFormatter {
  static const _maximoDeDigitos = 10;

  String _limpar(String texto) {
    final saida = StringBuffer();
    var temVirgula = false;
    var inteiros = 0;
    var centavos = 0;
    for (final letra in texto.replaceAll('.', ',').split('')) {
      if (letra == ',') {
        if (temVirgula) continue;
        temVirgula = true;
        saida.write(inteiros == 0 ? '0,' : ',');
        continue;
      }
      if (!RegExp(r'^[0-9]$').hasMatch(letra)) continue;
      if (temVirgula) {
        if (centavos == 2) continue;
        centavos++;
      } else {
        if (inteiros == _maximoDeDigitos) continue;
        inteiros++;
      }
      saida.write(letra);
    }
    return saida.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue antigo,
    TextEditingValue novo,
  ) {
    final limpo = _limpar(novo.text);
    if (limpo == novo.text) return novo;
    if (limpo.length == novo.text.length) return novo.copyWith(text: limpo);
    if (limpo == antigo.text) return antigo;
    return TextEditingValue(
      text: limpo,
      selection: TextSelection.collapsed(offset: limpo.length),
    );
  }
}
