import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/fatura.dart';
import 'cores.dart';

DateTime? vencimentoNoCartao(CartaoDeCredito? cartao, DateTime? compra) =>
    cartao == null || compra == null
    ? null
    : vencimentoDaFatura(
        compra,
        fechamento: cartao.fechamento,
        vencimento: cartao.vencimento,
      );

class CampoCartao extends ConsumerWidget {
  const CampoCartao({super.key, required this.id, required this.aoMudar});

  final int? id;
  final ValueChanged<CartaoDeCredito?> aoMudar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartoes =
        ref.watch(cartoesProvider).value ?? const <CartaoDeCredito>[];
    if (cartoes.isEmpty) return const SizedBox.shrink();
    final atual = cartoes.any((c) => c.id == id) ? id : null;
    return DropdownButtonFormField<int?>(
      key: ValueKey((cartoes.length, atual)),
      initialValue: atual,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Cartão',
        helperText: 'Entra na fatura deste cartão',
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('Não foi no cartão')),
        for (final cartao in cartoes)
          DropdownMenuItem(
            value: cartao.id,
            child: Row(
              spacing: 8,
              children: [
                Icon(Icons.credit_card, color: corDoCartao(cartao)),
                Text(cartao.nome),
              ],
            ),
          ),
      ],
      onChanged: (escolha) =>
          aoMudar(cartoes.where((c) => c.id == escolha).firstOrNull),
    );
  }
}
