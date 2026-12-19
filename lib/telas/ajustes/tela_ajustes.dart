import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import '../../app/provedores.dart';
import '../../app/rotina.dart';
import '../../core/datas.dart';
import '../../dados/repositorio.dart';
import '../comum/componentes.dart';
import 'acoes_de_ajustes.dart';
import 'tela_avisos.dart';
import '../pessoas/meios_da_pessoa.dart';
import 'tela_backup.dart';
import 'tela_nuvem.dart';
import 'tela_seguranca.dart';
import 'tela_cartoes.dart';
import 'tela_categorias.dart';

class TelaAjustes extends ConsumerWidget {
  const TelaAjustes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.label),
              title: const Text('Categorias e orçamento'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrirTela(context, const TelaCategorias()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.credit_card),
              title: const Text('Cartões de crédito'),
              subtitle: Text(switch (ref.watch(cartoesProvider).value?.length ??
                  0) {
                0 => 'Cadastre para a fatura aparecer em Contas',
                1 => '1 cartão',
                final n => '$n cartões',
              }),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrirTela(context, const TelaCartoes()),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.photo_library),
              title: const Text('Apagar comprovantes antigos'),
              subtitle: Text(
                '$diasParaGuardarAnexos dias depois de pago ou do grupo '
                'encerrado. Anexos ocupam '
                '${megas(ref.watch(tamanhoDosAnexosProvider).value ?? 0)}.',
              ),
              value: ref.watch(limparAnexosProvider).value ?? true,
              onChanged: (ligar) async {
                final repositorio = ref.read(repositorioProvider);
                await ref.read(limparAnexosProvider.notifier).salvar(ligar);
                if (ligar) {
                  await repositorio.limparAnexosAntigos(ref.read(hojeProvider));
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.account_balance),
              title: const Text('Contas e investimentos'),
              subtitle: Text(
                switch (ref.watch(contasBancariasProvider).value?.length ?? 0) {
                  0 => 'Cadastre as suas e as de outras pessoas',
                  1 => '1 conta',
                  final n => '$n contas',
                },
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrirTela(context, const TelaMeusMeios()),
            ),
            const Divider(),
            if (!kIsWeb)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.add_to_home_screen),
                title: const Text('Widget na tela inicial'),
                subtitle: const Text(
                  'O que vence hoje e o botão "+ Gasto" para lançar rápido',
                ),
                onTap: () async {
                  final mensageiro = ScaffoldMessenger.of(context);
                  if (await ref.read(widgetDaTelaProvider).fixar()) return;
                  mensageiro.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Segure o dedo na tela inicial do celular, toque em '
                        'Widgets e escolha Avia!.',
                      ),
                    ),
                  );
                },
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.notifications_active),
              title: const Text('Avisos e notificações'),
              subtitle: Text(
                (ref.watch(configAvisosProvider).value?.ativos ?? true)
                    ? 'Lembretes ligados, horário e permissões'
                    : 'Lembretes desligados',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrirTela(context, const TelaAvisos()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.upload_file),
              title: const Text('Backup e Google Drive'),
              subtitle: Text(
                ref.watch(ultimoBackupProvider).value == null
                    ? 'Nenhum backup feito neste celular'
                    : 'Último backup: ${formatarData(ref.watch(ultimoBackupProvider).value!)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrirTela(context, const TelaBackup()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cloud_sync),
              title: const Text('Nuvem'),
              subtitle: Text(
                (ref.watch(nuvemAtivaProvider).value ?? false)
                    ? 'Ligada: mesmos dados em vários aparelhos'
                    : 'Os mesmos dados em vários aparelhos',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrirTela(context, const TelaNuvem()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock),
              title: const Text('Segurança e acesso'),
              subtitle: const Text('Bloqueio, privacidade e excluir conta'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrirTela(context, const TelaSeguranca()),
            ),
          ],
        ),
      ),
    );
  }
}
