import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'provedores.dart';

class MesEscolhido extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void escolher(DateTime? mes) {
    final hoje = ref.read(hojeProvider);
    final ehAtual =
        mes != null && mes.year == hoje.year && mes.month == hoje.month;
    state = mes == null || ehAtual ? null : DateTime(mes.year, mes.month);
  }
}

final mesEscolhidoProvider = NotifierProvider<MesEscolhido, DateTime?>(
  MesEscolhido.new,
);

final mesProvider = Provider<DateTime>((ref) {
  final hoje = ref.watch(hojeProvider);
  return ref.watch(mesEscolhidoProvider) ?? DateTime(hoje.year, hoje.month);
});

bool apareceNoMes({
  required DateTime vencimento,
  required bool quitado,
  required DateTime mes,
  required DateTime hoje,
}) {
  if (vencimento.year == mes.year && vencimento.month == mes.month) {
    return true;
  }
  final mesAtual = mes.year == hoje.year && mes.month == hoje.month;
  return mesAtual && !quitado && vencimento.isBefore(mes);
}
