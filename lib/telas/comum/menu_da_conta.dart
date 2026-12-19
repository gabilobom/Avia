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
import 'larguras.dart';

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

  Future<void> _abrirMenu(BuildContext context, WidgetRef ref) async {
    final larga = telaLarga(context);
    final opcao = await Navigator.of(context).push<_Opcao>(
      PageRouteBuilder(
        // Na tela larga é uma gaveta do lado direito; tocar fora fecha.
        opaque: !larga,
        barrierDismissible: larga,
        barrierColor: larga ? Colors.black54 : null,
        pageBuilder: (_, _, _) => larga
            ? const Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 380,
                  child: AvisosFlutuantes(
                    margem: 16,
                    child: _TelaMenuDaConta(),
                  ),
                ),
              )
            : const _TelaMenuDaConta(),
        transitionsBuilder: (_, animacao, _, filho) => SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animacao),
          child: filho,
        ),
      ),
    );
    if (opcao == null || !context.mounted) return;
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Conta',
      icon: const Icon(Icons.account_circle),
      onPressed: () => _abrirMenu(context, ref),
    );
  }
}

class _TelaMenuDaConta extends ConsumerWidget {
  const _TelaMenuDaConta();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(sessaoProvider).value?.usuario;
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final textos = tema.textTheme;
    final nome = usuario?.nome?.trim();
    final email = usuario?.email?.trim();
    final inicial = (nome != null && nome.isNotEmpty)
        ? nome[0].toUpperCase()
        : (email != null && email.isNotEmpty)
        ? email[0].toUpperCase()
        : null;

    Widget item(_Opcao opcao, IconData icone, String titulo) {
      return ListTile(
        leading: Icon(icone),
        title: Text(titulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).pop(opcao),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Conta')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            if (nome != null || email != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  spacing: 16,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: cores.primaryContainer,
                      foregroundColor: cores.onPrimaryContainer,
                      child: inicial != null
                          ? Text(inicial, style: textos.titleLarge)
                          : const Icon(Icons.person),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (nome != null && nome.isNotEmpty)
                            Text(nome, style: textos.titleMedium),
                          if (email != null && email.isNotEmpty)
                            Text(
                              email,
                              style: textos.bodyMedium?.copyWith(
                                color: cores.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
            ],
            item(_Opcao.aparencia, Icons.palette, 'Aparência'),
            item(_Opcao.cartoes, Icons.credit_card, 'Cartões'),
            item(_Opcao.categorias, Icons.label, 'Categorias'),
            item(_Opcao.chaves, Icons.pix, 'Minhas chaves Pix'),
            item(_Opcao.ajustes, Icons.settings, 'Ajustes'),
            const Divider(height: 16),
            ListTile(
              leading: Icon(Icons.logout, color: cores.error),
              title: Text('Sair', style: TextStyle(color: cores.error)),
              onTap: () => Navigator.of(context).pop(_Opcao.sair),
            ),
          ],
        ),
      ),
    );
  }
}
