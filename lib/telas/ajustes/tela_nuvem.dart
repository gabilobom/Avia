import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import 'acoes_de_ajustes.dart';
import '../../servicos/sincronizacao.dart';

class TelaNuvem extends ConsumerStatefulWidget {
  const TelaNuvem({super.key});

  @override
  ConsumerState<TelaNuvem> createState() => _TelaNuvemState();
}

class _TelaNuvemState extends ConsumerState<TelaNuvem>
    with AcoesDeAjustes<TelaNuvem> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuvem (Firestore)')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Salvar meus dados na nuvem'),
              subtitle: const Text(
                'Mesmos dados no celular, no PC e no iPhone. Só a sua conta '
                'acessa. Comprovantes ficam no aparelho e no Drive.',
              ),
              value: ref.watch(nuvemAtivaProvider).value ?? false,
              onChanged: ocupado
                  ? null
                  : (ligar) => executar(() => ligarNuvem(ligar)),
            ),
            if (ref.watch(nuvemAtivaProvider).value ?? false)
              Builder(
                builder: (context) {
                  final uso = ref.watch(envioParaNuvemProvider);
                  final bytes = ref.watch(tamanhoNaNuvemProvider).value ?? 0;
                  final espaco = bytes / espacoGratuito;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(
                        'Espaço: ${megas(bytes)} de 1 GB grátis '
                        '(${(espaco * 100).toStringAsFixed(espaco < 0.01 ? 2 : 0)}%)',
                      ),
                      LinearProgressIndicator(value: espaco.clamp(0, 1)),
                      Text(
                        'Gravações hoje: ${uso.gravacoesHoje} de '
                        '$limiteDiarioDeGravacoes '
                        '(o grátis vai até $gravacoesGratuitasPorDia)',
                      ),
                      LinearProgressIndicator(
                        value: uso.gravacoesHoje / limiteDiarioDeGravacoes,
                      ),
                      if (uso.limiteDoDia)
                        const Text(
                          'Limite do dia atingido. O envio volta amanhã, '
                          'sem perder nada.',
                        ),
                      if (espaco >= 0.5)
                        const Text(
                          'A nuvem passou da metade do espaço grátis. Apague '
                          'dados antigos ou fale comigo.',
                        ),
                      if (uso.pendentes > 0)
                        Text(
                          '${uso.pendentes} alteração(ões) esperando envio.',
                        ),
                      if (uso.erro case final erro?)
                        Text(
                          erro,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
