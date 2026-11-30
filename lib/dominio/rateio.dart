List<int> dividirPorCotas(int total, List<int> cotas) {
  final soma = cotas.fold(0, (a, b) => a + b);
  if (soma <= 0 || cotas.any((c) => c < 0)) {
    return List.filled(cotas.length, 0);
  }
  var acumulado = 0;
  var distribuido = 0;
  return [
    for (final cota in cotas)
      () {
        acumulado += cota;
        final ate = (total * acumulado + soma - 1) ~/ soma;
        final parte = ate - distribuido;
        distribuido = ate;
        return parte;
      }(),
  ];
}
