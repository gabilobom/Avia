bool noPeriodo(
  DateTime vencimento, {
  required bool quitado,
  required DateTime mes,
  required DateTime hoje,
}) {
  final doMes = vencimento.year == mes.year && vencimento.month == mes.month;
  if (doMes) return true;
  final ehMesAtual = mes.year == hoje.year && mes.month == hoje.month;
  return ehMesAtual && !quitado && vencimento.isBefore(hoje);
}
