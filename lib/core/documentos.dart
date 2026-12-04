String somenteDigitos(String texto) => texto.replaceAll(RegExp(r'\D'), '');

bool cnpjValido(String texto) {
  final d = somenteDigitos(texto);
  if (d.length != 14 || RegExp(r'^(\d)\1+$').hasMatch(d)) return false;
  int digito(int tamanho) {
    final pesos = tamanho == 12
        ? [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
        : [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    var soma = 0;
    for (var i = 0; i < tamanho; i++) {
      soma += int.parse(d[i]) * pesos[i];
    }
    final resto = soma % 11;
    return resto < 2 ? 0 : 11 - resto;
  }

  return digito(12) == int.parse(d[12]) && digito(13) == int.parse(d[13]);
}

String formatarCnpj(String texto) {
  final d = somenteDigitos(texto);
  if (d.length != 14) return texto.trim();
  return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/'
      '${d.substring(8, 12)}-${d.substring(12)}';
}
