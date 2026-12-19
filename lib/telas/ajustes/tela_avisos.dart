import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotina.dart';
import '../../dominio/avisos.dart';
import 'acoes_de_ajustes.dart';
import 'permissoes_dos_avisos.dart';
import '../comum/larguras.dart';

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
              DropdownButtonFormField<int>(
                key: ValueKey(('repetir', config.repetirACadaHoras)),
                initialValue: config.repetirACadaHoras,
                decoration: const InputDecoration(
                  labelText: 'Tocar de novo, como despertador',
                  helperText:
                      'Vale para conta que vence hoje ou já venceu e não foi '
                      'paga, até as ${ConfigAvisos.horaLimiteDaRepeticao}h. '
                      'Toque em Adiar no aviso para escolher o horário.',
                ),
                items: [
                  for (final horas in ConfigAvisos.opcoesDeRepeticao)
                    DropdownMenuItem(
                      value: horas,
                      child: Text(switch (horas) {
                        0 => 'Não repetir',
                        1 => 'A cada hora',
                        _ => 'A cada $horas horas',
                      }),
                    ),
                ],
                onChanged: config.ativos
                    ? (horas) => ref
                          .read(configAvisosProvider.notifier)
                          .salvar(config.copiar(repetirACadaHoras: horas))
                    : null,
              ),
              const SizedBox(height: 12),
              Text('Ou só em dias escolhidos', style: textos.titleSmall),
              Text(
                config.diasEscolhidos.isEmpty
                    ? 'Ex.: 7 e 2 avisam 7 e 2 dias antes, no dia e depois.'
                    : 'Avisa ${(config.diasEscolhidos.toList()..sort((a, b) => b.compareTo(a))).join(' e ')} dia(s) antes, no dia e depois.',
                style: textos.bodySmall,
              ),
              Wrap(
                spacing: 8,
                runSpacing: espacoEntreLinhas(context),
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
              if (config.diasEscolhidos.isNotEmpty)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Avisar todo dia até pagar'),
                  subtitle: const Text('Não só nos dias marcados'),
                  value: config.insistir,
                  onChanged: config.ativos
                      ? (ligar) => ref
                            .read(configAvisosProvider.notifier)
                            .salvar(config.copiar(insistir: ligar))
                      : null,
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
              'Cobre os próximos $diasAgendados dias e renova ao abrir o app.',
              style: textos.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
