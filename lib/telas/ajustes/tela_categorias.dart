import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../comum/componentes.dart';

class TelaCategorias extends ConsumerWidget {
  const TelaCategorias({super.key});

  Future<void> _definirLimite(
    BuildContext context,
    WidgetRef ref,
    Categoria categoria,
  ) async {
    final repositorio = ref.read(repositorioProvider);
    var texto = switch (categoria.limiteMensal) {
      final int valor => centavosParaCampo(valor),
      null => '',
    };
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text('Orçamento de ${categoria.nome}'),
        content: TextFormField(
          initialValue: texto,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: 'R\$ ',
            helperText: 'Por mês. Deixe vazio para não ter limite.',
          ),
          onChanged: (valor) => texto = valor,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    final limite = lerCentavos(texto);
    await repositorio.definirLimite(
      categoria.id,
      limite != null && limite > 0 ? limite : null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias e orçamento')),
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
                        subtitle: Text(
                          categoria.limiteMensal == null
                              ? 'Sem orçamento · toque para definir'
                              : 'Orçamento: '
                                    '${formatarCentavos(categoria.limiteMensal!)} por mês',
                        ),
                        onTap: () => _definirLimite(context, ref, categoria),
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
