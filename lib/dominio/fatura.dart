DateTime _dia(int ano, int mes, int dia) {
  final ultimo = DateTime(ano, mes + 1, 0).day;
  return DateTime(ano, mes, dia > ultimo ? ultimo : dia);
}

DateTime vencimentoDaFatura(
  DateTime compra, {
  required int fechamento,
  required int vencimento,
}) {
  var fecha = _dia(compra.year, compra.month, fechamento);
  if (!compra.isBefore(fecha)) {
    fecha = _dia(compra.year, compra.month + 1, fechamento);
  }
  var vence = _dia(fecha.year, fecha.month, vencimento);
  if (!vence.isAfter(fecha)) {
    vence = _dia(fecha.year, fecha.month + 1, vencimento);
  }
  return vence;
}
