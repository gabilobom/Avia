import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/financas.dart';
import '../../core/datas.dart';
import '../../dominio/fatura.dart';

class SugestaoDeFatura extends ConsumerWidget {
  const SugestaoDeFatura({
    super.key,
    required this.dataDaCompra,
    required this.aoUsar,
  });

  final DateTime? dataDaCompra;
  final ValueChanged<DateTime> aoUsar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartao = ref.watch(cartaoProvider).value;
    final data = dataDaCompra;
    if (cartao == null || !cartao.completo || data == null) {
      return const SizedBox.shrink();
    }
    final vence = vencimentoDaFatura(
      data,
      fechamento: cartao.fechamento!,
      vencimento: cartao.vencimento!,
    );
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => aoUsar(vence),
        icon: const Icon(Icons.credit_card),
        label: Text('Cai na fatura de ${formatarData(vence)} · usar'),
      ),
    );
  }
}
