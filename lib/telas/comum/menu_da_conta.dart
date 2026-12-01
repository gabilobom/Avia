import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../ajustes/tela_ajustes.dart';
import '../ajustes/tela_cartoes.dart';
import '../ajustes/tela_categorias.dart';
import '../ajustes/tela_chaves.dart';
import 'componentes.dart';
import 'cores.dart';

enum _Opcao { aparencia, cartoes, categorias, chaves, ajustes, sair }

void abrirAparencia(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _Aparencia(),
  );
}

class _Aparencia extends ConsumerWidget {
  const _Aparencia();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoDoTemaProvider);
    final cor = ref.watch(corDoTemaProvider);
    final tema = Theme.of(context);

    Widget opcao(int? valor, Color amostra, String rotulo) {
      final marcada = valor == cor;
      return Semantics(
        button: true,
        selected: marcada,
        label: rotulo,
        child: InkResponse(
          onTap: () => ref.read(corDoTemaProvider.notifier).escolher(valor),
          radius: 26,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: amostra,
              shape: BoxShape.circle,
              border: Border.all(
                color: marcada
                    ? tema.colorScheme.onSurface
                    : tema.colorScheme.outlineVariant,
                width: marcada ? 3 : 1,
              ),
            ),
            child: marcada
                ? const Icon(Icons.check, color: Colors.white)
                : null,
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text('Aparência', style: tema.textTheme.titleLarge),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('Do celular'),
                ),
                ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Escuro')),
              ],
              selected: {modo},
              onSelectionChanged: (escolha) => ref
                  .read(modoDoTemaProvider.notifier)
                  .escolher(escolha.single),
            ),
            Text('Cor do tema', style: tema.textTheme.titleMedium),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                opcao(null, marromEscuro, 'Avia, marrom e ouro'),
                for (final (i, amostra) in coresDisponiveis.indexed)
                  opcao(amostra.toARGB32(), amostra, 'Cor ${i + 1}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MenuDaConta extends ConsumerWidget {
  const MenuDaConta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(sessaoProvider).value?.usuario;
    final identificacao = [?usuario?.nome, ?usuario?.email].join('\n');
    return PopupMenuButton<_Opcao>(
      tooltip: 'Conta',
      icon: const Icon(Icons.account_circle),
      onSelected: (opcao) async {
        switch (opcao) {
          case _Opcao.aparencia:
            abrirAparencia(context);
          case _Opcao.cartoes:
            abrirTela(context, const TelaCartoes());
          case _Opcao.categorias:
            abrirTela(context, const TelaCategorias());
          case _Opcao.chaves:
            abrirTela(context, const TelaChaves());
          case _Opcao.ajustes:
            abrirTela(context, const TelaAjustes());
          case _Opcao.sair:
            final mensageiro = ScaffoldMessenger.of(context);
            try {
              await ref.read(autenticacaoProvider).sair();
            } on Exception {
              mensageiro.showSnackBar(
                const SnackBar(content: Text('Não foi possível sair')),
              );
            }
        }
      },
      itemBuilder: (_) => [
        if (identificacao.isNotEmpty)
          PopupMenuItem(enabled: false, child: Text(identificacao)),
        const PopupMenuItem(
          value: _Opcao.aparencia,
          child: ListTile(
            leading: Icon(Icons.palette),
            title: Text('Aparência'),
          ),
        ),
        const PopupMenuItem(
          value: _Opcao.cartoes,
          child: ListTile(
            leading: Icon(Icons.credit_card),
            title: Text('Cartões'),
          ),
        ),
        const PopupMenuItem(
          value: _Opcao.categorias,
          child: ListTile(
            leading: Icon(Icons.label),
            title: Text('Categorias'),
          ),
        ),
        const PopupMenuItem(
          value: _Opcao.chaves,
          child: ListTile(
            leading: Icon(Icons.pix),
            title: Text('Minhas chaves Pix'),
          ),
        ),
        const PopupMenuItem(
          value: _Opcao.ajustes,
          child: ListTile(
            leading: Icon(Icons.settings),
            title: Text('Ajustes'),
          ),
        ),
        const PopupMenuItem(
          value: _Opcao.sair,
          child: ListTile(leading: Icon(Icons.logout), title: Text('Sair')),
        ),
      ],
    );
  }
}
