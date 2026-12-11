import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/rotina.dart';
import '../comum/componentes.dart';
import 'tela_backup.dart';

class LembreteDeBackup extends ConsumerWidget {
  const LembreteDeBackup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registro = ref.watch(ultimoBackupProvider);
    if (!registro.hasValue) return const SizedBox.shrink();
    final ultimo = registro.value;
    final hoje = ref.watch(hojeProvider);
    if (ultimo != null &&
        hoje.difference(ultimo).inDays < diasParaLembrarDoBackup) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.upload_file),
        title: Text(
          ultimo == null ? 'Faça seu primeiro backup' : 'Backup antigo',
        ),
        subtitle: const Text('Sem ele, perder o celular apaga os dados.'),
        onTap: () => abrirTela(context, const TelaBackup()),
      ),
    );
  }
}
