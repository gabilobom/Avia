import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/perfil.dart';

enum _Acao { camera, galeria, remover }

/// Foto da conta, ou a inicial do nome quando não há foto.
class FotoDaConta extends ConsumerWidget {
  const FotoDaConta({super.key, required this.raio, this.inicial});

  final double raio;
  final String? inicial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foto = ref.watch(fotoDoPerfilProvider).value;
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return CircleAvatar(
      radius: raio,
      backgroundColor: cores.primaryContainer,
      foregroundColor: cores.onPrimaryContainer,
      foregroundImage: foto == null ? null : MemoryImage(foto),
      onForegroundImageError: foto == null ? null : (_, _) {},
      child: inicial != null
          ? Text(
              inicial!,
              // O estilo do título traz a cor do fundo da tela, que some aqui.
              style: tema.textTheme.titleLarge?.copyWith(
                color: cores.onPrimaryContainer,
              ),
            )
          : const Icon(Icons.person),
    );
  }
}

/// A foto com o botão de trocar.
class FotoEditavel extends ConsumerWidget {
  const FotoEditavel({super.key, this.inicial});

  final String? inicial;

  Future<void> _trocar(BuildContext context, WidgetRef ref) async {
    final mensageiro = ScaffoldMessenger.of(context);
    final escolher = ref.read(escolhedorDeFotoProvider);
    final perfil = ref.read(fotoDoPerfilProvider.notifier);
    final temFoto = ref.read(fotoDoPerfilProvider).value != null;
    final acao = await showModalBottomSheet<_Acao>(
      context: context,
      showDragHandle: true,
      builder: (folha) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // No navegador, escolher a imagem já oferece a câmera do celular.
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Tirar foto'),
                onTap: () => Navigator.pop(folha, _Acao.camera),
              ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Escolher imagem'),
              onTap: () => Navigator.pop(folha, _Acao.galeria),
            ),
            if (temFoto)
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Remover foto'),
                onTap: () => Navigator.pop(folha, _Acao.remover),
              ),
          ],
        ),
      ),
    );
    if (acao == null) return;
    try {
      if (acao == _Acao.remover) {
        await perfil.definir(null);
        return;
      }
      final foto = await escolher(camera: acao == _Acao.camera);
      if (foto != null) await perfil.definir(foto);
    } on Exception {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Não foi possível usar essa imagem')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cores = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Trocar foto',
      child: Semantics(
        button: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _trocar(context, ref),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(4),
                child: FotoDaConta(raio: 32, inicial: inicial),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 13,
                  backgroundColor: cores.surface,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: cores.primary,
                    foregroundColor: cores.onPrimary,
                    child: const Icon(Icons.photo_camera, size: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
