import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/exclusao.dart';
import '../../app/provedores.dart';
import '../../servicos/autenticacao.dart';
import '../../servicos/convites.dart';
import 'acoes_de_ajustes.dart';

class TelaExcluirConta extends ConsumerStatefulWidget {
  const TelaExcluirConta({super.key});

  @override
  ConsumerState<TelaExcluirConta> createState() => _TelaExcluirContaState();
}

class _TelaExcluirContaState extends ConsumerState<TelaExcluirConta>
    with AcoesDeAjustes<TelaExcluirConta> {
  bool _excluindo = false;

  Future<void> _excluir() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Excluir a conta?'),
        content: const Text(
          'Não dá para desfazer. O Google vai pedir para você confirmar que '
          'é você.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogo).colorScheme.error,
              foregroundColor: Theme.of(dialogo).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Excluir tudo'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;
    setState(() => _excluindo = true);
    await executar(() async {
      try {
        final conviteRemovido = await ref
            .read(exclusaoDeContaProvider)
            .excluir();
        return conviteRemovido
            ? 'Conta excluída.'
            : 'Conta excluída. Seu e-mail ainda está na lista de convites.';
      } on EntradaCancelada {
        return 'Exclusão cancelada. Nada foi apagado.';
      } on ContaDiferente {
        return 'Escolha a mesma conta do Google que está em uso. '
            'Nada foi apagado.';
      } on FirebaseException catch (erro) {
        debugPrint('Falha ao excluir: $erro');
        return 'Não foi possível excluir tudo. Confira a internet e tente de '
            'novo.';
      }
    });
    if (mounted) setState(() => _excluindo = false);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final cores = Theme.of(context).colorScheme;
    final acesso = ref.watch(acessoProvider).value;
    final email = ref.watch(sessaoProvider).value?.usuario.email;

    Widget item(String texto) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('•  '),
        Expanded(child: Text(texto)),
      ],
    );

    return PopScope(
      canPop: !_excluindo,
      child: Scaffold(
        appBar: AppBar(title: const Text('Excluir conta')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (email != null) Text('Conta: $email'),
                  Text('O que será apagado', style: textos.titleMedium),
                  item(
                    'Tudo que você cadastrou: contas, cobranças, pessoas, '
                    'cartões, investimentos, anexos e foto do perfil, neste '
                    'aparelho e na nuvem.',
                  ),
                  item(
                    'As contas que você mandou para outras pessoas somem do '
                    'Avia! delas.',
                  ),
                  item('O seu login no Avia!.'),
                  const SizedBox(height: 4),
                  Text('O que continua', style: textos.titleMedium),
                  item(
                    'Backups no seu Google Drive ou salvos por você. Os do '
                    'Drive ficam na pasta Avia.',
                  ),
                  item(
                    'Dados guardados em outros aparelhos seus, até você '
                    'desinstalar o app ou limpar o navegador neles.',
                  ),
                  item('O que outras pessoas lançaram com o seu e-mail.'),
                  if (acesso == Acesso.dono)
                    item(
                      'A lista de convidados e o seu acesso de quem cuida do '
                      'app, que só saem pelo console do Firebase.',
                    ),
                  const SizedBox(height: 8),
                  if (acesso != Acesso.semConvite)
                    OutlinedButton.icon(
                      onPressed: ocupado ? null : () => executar(fazerBackup),
                      icon: const Icon(Icons.save_alt),
                      label: const Text('Guardar um backup antes'),
                    ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: cores.error,
                      foregroundColor: cores.onError,
                    ),
                    onPressed: ocupado ? null : _excluir,
                    icon: _excluindo
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_forever),
                    label: Text(
                      _excluindo ? 'Excluindo...' : 'Excluir minha conta',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
