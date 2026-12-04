import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotina.dart';
import '../../dominio/avisos.dart';
import 'acoes_de_ajustes.dart';
import 'permissoes_dos_avisos.dart';

class TelaAvisos extends ConsumerStatefulWidget {
  const TelaAvisos({super.key});

  @override
  ConsumerState<TelaAvisos> createState() => _TelaAvisosState();
}

class _TelaAvisosState extends ConsumerState<TelaAvisos>
    with AcoesDeAjustes<TelaAvisos> {
  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final config = ref.watch(configAvisosProvider).value;
    String doisDigitos(int n) => n.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Avisos')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (kIsWeb)
              const Text(
                'Os avisos de vencimento funcionam no app Android. Na versão '
                'web, confira o Início.',
              ),
            if (config != null && !kIsWeb) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Receber lembretes'),
                value: config.ativos,
                onChanged: (ligar) => ligarAvisos(config, ligar),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: config.ativos,
                leading: const Icon(Icons.schedule),
                title: const Text('Horário do aviso'),
                subtitle: Text(
                  'Por volta de ${doisDigitos(config.hora)}:'
                  '${doisDigitos(config.minuto)}',
                ),
                onTap: () => escolherHorario(config),
              ),
              DropdownButtonFormField<int>(
                key: ValueKey(config.diasAntes),
                initialValue: config.diasAntes,
                decoration: InputDecoration(
                  labelText: 'Avisar antes de vencer',
                  helperText: config.diasEscolhidos.isEmpty
                      ? 'Repete todo dia até marcar como pago'
                      : 'Desativado: você escolheu dias específicos abaixo',
                ),
                items: [
                  for (final dias in ConfigAvisos.opcoesDeDiasAntes)
                    DropdownMenuItem(
                      value: dias,
                      child: Text(switch (dias) {
                        0 => 'Só no dia',
                        1 => '1 dia antes',
                        _ => '$dias dias antes',
                      }),
                    ),
                ],
                onChanged: config.ativos && config.diasEscolhidos.isEmpty
                    ? (dias) => ref
                          .read(configAvisosProvider.notifier)
                          .salvar(config.copiar(diasAntes: dias))
                    : null,
              ),
              const SizedBox(height: 12),
              Text('Ou só em dias escolhidos', style: textos.titleSmall),
              Text(
                config.diasEscolhidos.isEmpty
                    ? 'Marque, por exemplo, 7 e 2 para avisar 7 dias e 2 dias antes. '
                          'Vale para todos os meses. Sempre avisa no dia e todo dia depois de vencer.'
                    : 'Avisa ${(config.diasEscolhidos.toList()..sort((a, b) => b.compareTo(a))).join(' e ')} dia(s) antes, no dia e todo dia depois de vencer.',
                style: textos.bodySmall,
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final dias in ConfigAvisos.opcoesDeDiasEscolhidos)
                    FilterChip(
                      label: Text('$dias'),
                      selected: config.diasEscolhidos.contains(dias),
                      onSelected: config.ativos
                          ? (marcado) => ref
                                .read(configAvisosProvider.notifier)
                                .salvar(
                                  config.copiar(
                                    diasEscolhidos: [
                                      for (final d in config.diasEscolhidos)
                                        if (d != dias) d,
                                      if (marcado) dias,
                                    ],
                                  ),
                                )
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (!kIsWeb) const PermissoesDosAvisos(),
            OutlinedButton.icon(
              onPressed: ocupado
                  ? null
                  : () => executar(() async {
                      final mensageiro = ScaffoldMessenger.of(context);
                      final avisos = ref.read(avisosProvider);
                      if (!await avisos.pedirPermissao()) {
                        return 'Permita as notificações do Avia! no Android.';
                      }
                      await avisos.testar();
                      if (mounted) {
                        mensageiro.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Teste enviado. Se não aparecer em pop-up, '
                              'ative notificações flutuantes nas configurações '
                              'do Android.',
                            ),
                          ),
                        );
                      }
                      return null;
                    }),
              icon: const Icon(Icons.notifications_active),
              label: const Text('Testar notificação'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: ocupado
                  ? null
                  : () => executar(() async {
                      final avisos = ref.read(avisosProvider);
                      if (!await avisos.pedirPermissao()) {
                        return 'Permita as notificações do Avia! no Android.';
                      }
                      await avisos.testarEm(const Duration(seconds: 5));
                      return 'Aviso agendado para 5 segundos. Minimize o app '
                          'para testar o pop-up.';
                    }),
              icon: const Icon(Icons.timer),
              label: const Text('Testar em 5s (minimize o app)'),
            ),
            const SizedBox(height: 8),
            Text(
              'Os avisos cobrem os próximos $diasAgendados dias e são '
              'renovados quando o app é aberto. Se não chegarem, confira '
              'as permissões acima.',
              style: textos.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
