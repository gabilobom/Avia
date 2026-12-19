import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../ajustes/tela_excluir_conta.dart';
import '../comum/componentes.dart';
import '../comum/larguras.dart';

class TelaSemConvite extends ConsumerWidget {
  const TelaSemConvite({super.key, this.falhou = false});

  final bool falhou;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(sessaoProvider).value?.usuario.email;
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LarguraMaxima(
              440,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      const LogoAvia(altura: 88),
                      Text(
                        falhou ? 'Sem conexão' : 'Acesso só por convite',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.headlineSmall,
                      ),
                      Text(
                        falhou
                            ? 'Não foi possível confirmar o seu convite. '
                                  'Conecte-se à internet e tente de novo.'
                            : 'O e-mail ${email ?? ''} não tem convite para '
                                  'usar o Avia!. Peça um convite a quem '
                                  'cuida do app e entre de novo.',
                        textAlign: TextAlign.center,
                      ),
                      if (falhou)
                        FilledButton.icon(
                          onPressed: () => ref.invalidate(acessoProvider),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tentar de novo'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => ref.read(autenticacaoProvider).sair(),
                        icon: const Icon(Icons.logout),
                        label: const Text('Sair'),
                      ),
                      if (!falhou)
                        TextButton(
                          onPressed: () =>
                              abrirTela(context, const TelaExcluirConta()),
                          child: const Text('Excluir minha conta'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
