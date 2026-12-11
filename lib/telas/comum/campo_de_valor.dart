import 'package:flutter/services.dart';

import '../../core/dinheiro.dart';

const tecladoDeValor = TextInputType.numberWithOptions(decimal: true);

const tecladoDeValorComSinal = TextInputType.numberWithOptions(
  decimal: true,
  signed: true,
);

final formatoDeValor = <TextInputFormatter>[FormatoDeValor()];

/// Para o saldo de uma conta, que pode estar negativo (cheque especial).
final formatoDeValorComSinal = <TextInputFormatter>[
  FormatoDeValor(aceitaNegativo: true),
];

class FormatoDeValor extends TextInputFormatter {
  FormatoDeValor({this.aceitaNegativo = false});

  final bool aceitaNegativo;

  static const _maximoDeDigitos = 10;
  static final _digito = RegExp(r'^[0-9]$');

  static bool _conta(String letra) => letra == ',' || _digito.hasMatch(letra);

  static String _limpar(String texto) {
    final inteiros = StringBuffer();
    final centavos = StringBuffer();
    var temVirgula = false;
    for (final letra in texto.split('')) {
      if (letra == ',') {
        temVirgula = true;
      } else if (!_digito.hasMatch(letra)) {
        continue;
      } else if (temVirgula) {
        if (centavos.length < 2) centavos.write(letra);
      } else if (inteiros.length < _maximoDeDigitos) {
        inteiros.write(letra);
      }
    }
    var inteira = inteiros.toString().replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (inteira.isEmpty && temVirgula) inteira = '0';
    return temVirgula ? '$inteira,$centavos' : inteira;
  }

  static String _formatar(String limpo) {
    final virgula = limpo.indexOf(',');
    if (virgula < 0) return comMilhar(limpo);
    return comMilhar(limpo.substring(0, virgula)) + limpo.substring(virgula);
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue antigo,
    TextEditingValue novo,
  ) {
    final a = antigo.text;
    final n = novo.text;
    final limite = a.length < n.length ? a.length : n.length;
    var inicio = 0;
    while (inicio < limite && a[inicio] == n[inicio]) {
      inicio++;
    }
    var fim = 0;
    while (fim < limite - inicio &&
        a[a.length - 1 - fim] == n[n.length - 1 - fim]) {
      fim++;
    }
    final inserido = n.substring(inicio, n.length - fim);
    final removido = a.substring(inicio, a.length - fim);
    var antes = a.substring(0, inicio).replaceAll('.', '');
    final depois = a.substring(a.length - fim).replaceAll('.', '');
    if (inserido.isEmpty &&
        removido.isNotEmpty &&
        removido.replaceAll('.', '').isEmpty &&
        antes.isNotEmpty) {
      antes = antes.substring(0, antes.length - 1);
    }
    final ateOCursor = _limpar(antes + inserido.replaceAll('.', ','));
    final limpo = _limpar(antes + inserido.replaceAll('.', ',') + depois);
    final negativo = aceitaNegativo && n.contains('-');
    final formatado = (negativo ? '-' : '') + _formatar(limpo);
    final quantos = ateOCursor.split('').where(_conta).length;
    var posicao = negativo ? 1 : 0;
    var vistos = 0;
    while (posicao < formatado.length && vistos < quantos) {
      if (_conta(formatado[posicao])) vistos++;
      posicao++;
    }
    return TextEditingValue(
      text: formatado,
      selection: TextSelection.collapsed(offset: posicao),
    );
  }
}
