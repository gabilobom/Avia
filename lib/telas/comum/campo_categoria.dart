import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';

const _nova = -1;

class CampoCategoria extends ConsumerWidget {
  const CampoCategoria({super.key, required this.id, required this.aoMudar});

  final int? id;
  final ValueChanged<int?> aoMudar;

  Future<void> _criar(BuildContext context, WidgetRef ref) async {
    final repositorio = ref.read(repositorioProvider);
    var nome = '';
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Nova categoria'),
        content: TextField(
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (texto) => nome = texto.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Criar'),
          ),
        ],
      ),
    );
    aoMudar(
      confirmado == true && nome.isNotEmpty
          ? await repositorio.criarCategoria(nome)
          : id,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias =
        ref.watch(categoriasProvider).value ?? const <Categoria>[];
    final atual = categorias.any((c) => c.id == id) ? id : null;
    return DropdownButtonFormField<int?>(
      key: ValueKey((categorias.length, atual)),
      initialValue: atual,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Categoria'),
      items: [
        const DropdownMenuItem(value: null, child: Text('Sem categoria')),
        for (final categoria in categorias)
          DropdownMenuItem(value: categoria.id, child: Text(categoria.nome)),
        const DropdownMenuItem(value: _nova, child: Text('Nova categoria…')),
      ],
      onChanged: (escolha) =>
          escolha == _nova ? _criar(context, ref) : aoMudar(escolha),
    );
  }
}
