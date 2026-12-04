import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import '../../app/provedores.dart';
import '../../servicos/convites.dart';
import 'tela_convidados.dart';
import 'acoes_de_ajustes.dart';
import '../comum/componentes.dart';

class TelaSeguranca extends ConsumerStatefulWidget {
  const TelaSeguranca({super.key});

  @override
  ConsumerState<TelaSeguranca> createState() => _TelaSegurancaState();
}

class _TelaSegurancaState extends ConsumerState<TelaSeguranca>
    with AcoesDeAjustes<TelaSeguranca> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Segurança e acesso')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (ref.watch(acessoProvider).value == Acesso.dono)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.how_to_reg),
                title: const Text('Quem pode entrar'),
                subtitle: const Text('Convide ou remova pessoas por e-mail'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => abrirTela(context, const TelaConvidados()),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Bloquear com digital ou senha'),
              subtitle: const Text('Também esconde o app nos recentes'),
              value: ref.watch(bloqueioLigadoProvider).value ?? false,
              onChanged: ocupado
                  ? null
                  : (ligar) => executar(() => ligarBloqueio(ligar)),
            ),
          ],
        ),
      ),
    );
  }
}
