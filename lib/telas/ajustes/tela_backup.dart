import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import '../../app/rotina.dart';
import '../../core/datas.dart';
import 'acoes_de_ajustes.dart';

class TelaBackup extends ConsumerStatefulWidget {
  const TelaBackup({super.key});

  @override
  ConsumerState<TelaBackup> createState() => _TelaBackupState();
}

class _TelaBackupState extends ConsumerState<TelaBackup>
    with AcoesDeAjustes<TelaBackup> {
  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final ultimo = ref.watch(ultimoBackupProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup e Google Drive')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 4),
            Text(
              ultimo == null
                  ? 'Nenhum backup feito neste celular.'
                  : 'Último backup: ${formatarData(ultimo)}',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: ocupado ? null : () => executar(fazerBackup),
              icon: const Icon(Icons.upload_file),
              label: const Text('Fazer backup'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: ocupado ? null : () => executar(restaurar),
              icon: const Icon(Icons.restore),
              label: const Text('Restaurar backup'),
            ),
            const SizedBox(height: 8),
            Text(
              'O arquivo tem seus dados sem senha: não compartilhe com outras '
              'pessoas.',
              style: textos.bodySmall,
            ),
            const SizedBox(height: 24),
            Text('Google Drive', style: textos.titleLarge),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Backup automático'),
              subtitle: const Text(
                'Uma vez por dia, ao abrir o app, numa área privada do Avia!',
              ),
              value: ref.watch(driveAutomaticoProvider).value ?? false,
              onChanged: ocupado
                  ? null
                  : (ligar) => executar(() => ligarDriveAutomatico(ligar)),
            ),
            OutlinedButton.icon(
              onPressed: ocupado ? null : () => executar(enviarAoDrive),
              icon: const Icon(Icons.cloud_upload),
              label: const Text('Salvar no Drive agora'),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: ocupado ? null : () => executar(restaurarDoDrive),
              icon: const Icon(Icons.cloud_download),
              label: const Text('Restaurar do Drive'),
            ),
          ],
        ),
      ),
    );
  }
}
