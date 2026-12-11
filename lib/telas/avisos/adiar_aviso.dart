import 'package:material_ui/material_ui.dart';

import '../../core/datas.dart';
import '../../dominio/avisos.dart';

/// Pergunta por quanto tempo adiar um lembrete, como a soneca do despertador.
/// Devolve a hora em que ele deve tocar de novo, ou nulo se a pessoa desistiu.
Future<DateTime?> escolherAdiamento(
  BuildContext context, {
  required DateTime agora,
  required ConfigAvisos config,
  String? titulo,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (folha) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                titulo ?? 'Lembrar de novo',
                style: Theme.of(folha).textTheme.titleLarge,
              ),
            ),
            for (final (rotulo, quando) in opcoesDeAdiamento(agora, config))
              ListTile(
                leading: const Icon(Icons.snooze),
                title: Text(rotulo),
                onTap: () => Navigator.pop(folha, quando),
              ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Escolher o horário'),
              onTap: () async {
                final hora = await showTimePicker(
                  context: folha,
                  initialTime: TimeOfDay.fromDateTime(
                    agora.add(const Duration(hours: 1)),
                  ),
                );
                if (hora == null || !folha.mounted) return;
                final hoje = somenteDia(agora);
                var quando = DateTime(
                  hoje.year,
                  hoje.month,
                  hoje.day,
                  hora.hour,
                  hora.minute,
                );
                // Horário que já passou hoje é amanhã nesse horário.
                if (!quando.isAfter(agora)) {
                  quando = DateTime(
                    hoje.year,
                    hoje.month,
                    hoje.day + 1,
                    hora.hour,
                    hora.minute,
                  );
                }
                Navigator.pop(folha, quando);
              },
            ),
          ],
        ),
      ),
    ),
  );
}
