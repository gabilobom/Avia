import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../comum/componentes.dart';
import 'formulario_chave.dart';

class TelaChaves extends ConsumerWidget {
  const TelaChaves({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chaves Pix')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioChave()),
        icon: const Icon(Icons.add),
        label: const Text('Chave'),
      ),
      body: Carregado(
        valor: ref.watch(chavesPixProvider),
        construir: (chaves) => chaves.isEmpty
            ? const Vazio('Cadastre a chave que vai nas cobranças.')
            : ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final chave in chaves)
                    ListTile(
                      leading: const Icon(Icons.pix),
                      title: Text(
                        chave.padrao
                            ? '${chave.apelido} (padrão)'
                            : chave.apelido,
                      ),
                      subtitle: Text('${chave.tipo} · ${chave.chave}'),
                      onTap: () =>
                          abrirTela(context, FormularioChave(chave: chave)),
                    ),
                ],
              ),
      ),
    );
  }
}
