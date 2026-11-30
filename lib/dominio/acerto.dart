class Transferencia {
  const Transferencia({
    required this.de,
    required this.para,
    required this.valor,
  });

  final int de;
  final int para;
  final int valor;
}

class Lancamento {
  const Lancamento({required this.pagador, required this.partes});

  final int pagador;
  final Map<int, int> partes;
}

Map<int, int> saldosDoGrupo(Iterable<Lancamento> lancamentos) {
  final saldos = <int, int>{};
  void somar(int pessoa, int valor) =>
      saldos.update(pessoa, (s) => s + valor, ifAbsent: () => valor);
  for (final lancamento in lancamentos) {
    for (final parte in lancamento.partes.entries) {
      somar(lancamento.pagador, parte.value);
      somar(parte.key, -parte.value);
    }
  }
  return saldos;
}

List<Transferencia> acertar(Map<int, int> saldos) {
  final credores = [
    for (final s in saldos.entries)
      if (s.value > 0) [s.key, s.value],
  ]..sort((a, b) => b[1].compareTo(a[1]));
  final devedores = [
    for (final s in saldos.entries)
      if (s.value < 0) [s.key, -s.value],
  ]..sort((a, b) => b[1].compareTo(a[1]));
  final transferencias = <Transferencia>[];
  var c = 0;
  var d = 0;
  while (c < credores.length && d < devedores.length) {
    final valor = credores[c][1] < devedores[d][1]
        ? credores[c][1]
        : devedores[d][1];
    transferencias.add(
      Transferencia(de: devedores[d][0], para: credores[c][0], valor: valor),
    );
    credores[c][1] -= valor;
    devedores[d][1] -= valor;
    if (credores[c][1] == 0) c++;
    if (devedores[d][1] == 0) d++;
  }
  return transferencias;
}
