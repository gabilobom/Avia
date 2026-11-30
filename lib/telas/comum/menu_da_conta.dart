import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';

class MenuDaConta extends ConsumerWidget {
  const MenuDaConta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(sessaoProvider).value?.usuario;
    final identificacao = [?usuario?.nome, ?usuario?.email].join('\n');
    return PopupMenuButton<bool>(
      tooltip: 'Conta',
      icon: const Icon(Icons.account_circle),
      onSelected: (_) async {
        final mensageiro = ScaffoldMessenger.of(context);
        try {
          await ref.read(autenticacaoProvider).sair();
        } on Exception {
          mensageiro.showSnackBar(
            const SnackBar(content: Text('Não foi possível sair')),
          );
        }
      },
      itemBuilder: (_) => [
        if (identificacao.isNotEmpty)
          PopupMenuItem(enabled: false, child: Text(identificacao)),
        const PopupMenuItem(value: true, child: Text('Sair')),
      ],
    );
  }
}
