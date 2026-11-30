import 'package:flutter/services.dart';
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
      appBar: const Cabecalho(
        titulo: 'Chaves Pix',
        subtitulo: 'Copie a chave na hora de pagar ou cobrar',
      ),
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
                    Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: const Icon(Icons.pix),
                        title: Text(
                          chave.padrao
                              ? '${chave.apelido} (padrão)'
                              : chave.apelido,
                        ),
                        subtitle: Text('${chave.tipo} · ${chave.chave}'),
                        trailing: FilledButton(
                          onPressed: () async {
                            final mensageiro = ScaffoldMessenger.of(context);
                            await Clipboard.setData(
                              ClipboardData(text: chave.chave),
                            );
                            mensageiro.showSnackBar(
                              const SnackBar(content: Text('Chave copiada')),
                            );
                          },
                          child: const Text('Copiar'),
                        ),
                        onTap: () =>
                            abrirTela(context, FormularioChave(chave: chave)),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
