import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../comum/componentes.dart';

class TelaCategorias extends ConsumerWidget {
  const TelaCategorias({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      body: SafeArea(
        child: Carregado(
          valor: ref.watch(categoriasProvider),
          construir: (categorias) => categorias.isEmpty
              ? const Vazio(
                  'Crie categorias ao cadastrar um boleto ou uma cobrança.',
                )
              : ListView(
                  children: [
                    for (final categoria in categorias)
                      ListTile(
                        title: Text(categoria.nome),
                        trailing: IconButton(
                          tooltip: 'Excluir',
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            final repositorio = ref.read(repositorioProvider);
                            if (await confirmarExclusao(
                              context,
                              'Os lançamentos ficam sem categoria.',
                            )) {
                              await repositorio.excluirCategoria(categoria.id);
                            }
                          },
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
