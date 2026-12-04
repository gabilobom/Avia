import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../comum/campo_de_valor.dart';
import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/busca.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';

class TelaCategorias extends ConsumerWidget {
  const TelaCategorias({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias e orçamento')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioCategoria()),
        icon: const Icon(Icons.add),
        label: const Text('Categoria'),
      ),
      body: SafeArea(
        child: Carregado(
          valor: ref.watch(categoriasProvider),
          construir: (categorias) => categorias.isEmpty
              ? const Vazio(
                  'Crie categorias como Moradia, Mercado e Lazer para ver para '
                  'onde vai o dinheiro.',
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    for (final categoria in categorias)
                      ListTile(
                        leading: CircleAvatar(
                          radius: 12,
                          backgroundColor:
                              corDe(categoria.cor) ??
                              Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                        ),
                        title: Text(categoria.nome),
                        subtitle: Text(
                          categoria.limiteMensal == null
                              ? 'Sem orçamento'
                              : 'Orçamento: '
                                    '${mostrarCentavos(categoria.limiteMensal!)} por mês',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => abrirTela(
                          context,
                          FormularioCategoria(categoria: categoria),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class FormularioCategoria extends ConsumerStatefulWidget {
  const FormularioCategoria({super.key, this.categoria});

  final Categoria? categoria;

  @override
  ConsumerState<FormularioCategoria> createState() =>
      _FormularioCategoriaState();
}

class _FormularioCategoriaState extends ConsumerState<FormularioCategoria> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.categoria?.nome);
  late final _limite = TextEditingController(
    text: switch (widget.categoria?.limiteMensal) {
      final int valor => centavosParaCampo(valor),
      null => '',
    },
  );
  late int? _cor = widget.categoria?.cor;

  @override
  void dispose() {
    _nome.dispose();
    _limite.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final limite = lerCentavos(_limite.text);
    await ref
        .read(repositorioProvider)
        .salvarCategoria(
          id: widget.categoria?.id,
          nome: _nome.text.trim(),
          cor: _cor,
          limite: limite != null && limite > 0 ? limite : null,
        );
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    if (!await confirmarExclusao(
      context,
      'Os lançamentos ficam sem categoria.',
    )) {
      return;
    }
    await repositorio.excluirCategoria(widget.categoria!.id);
    navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    final outras = (ref.watch(categoriasProvider).value ?? const <Categoria>[])
        .where((c) => c.id != widget.categoria?.id)
        .map((c) => normalizar(c.nome))
        .toSet();
    return Formulario(
      titulo: widget.categoria == null ? 'Nova categoria' : 'Categoria',
      chave: _chave,
      aoSalvar: _salvar,
      aoExcluir: widget.categoria == null ? null : _excluir,
      campos: [
        TextFormField(
          controller: _nome,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nome'),
          validator: (texto) {
            final nome = texto!.trim();
            if (nome.isEmpty) return 'Informe o nome';
            return outras.contains(normalizar(nome))
                ? 'Já existe uma categoria com esse nome'
                : null;
          },
        ),
        SeletorDeCor(cor: _cor, aoMudar: (cor) => setState(() => _cor = cor)),
        TextFormField(
          controller: _limite,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(
            labelText: 'Orçamento por mês (opcional)',
            prefixText: 'R\$ ',
            helperText: 'O Resumo avisa quando passar de 80%.',
          ),
          validator: (texto) =>
              texto!.trim().isNotEmpty && lerCentavos(texto) == null
              ? 'Valor inválido'
              : null,
        ),
      ],
    );
  }
}
