import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/codigo.dart';
import '../comum/componentes.dart';

class FormularioPessoa extends ConsumerStatefulWidget {
  const FormularioPessoa({super.key, this.pessoa});

  final Pessoa? pessoa;

  @override
  ConsumerState<FormularioPessoa> createState() => _FormularioPessoaState();
}

class _FormularioPessoaState extends ConsumerState<FormularioPessoa> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.pessoa?.nome);
  late final _telefone = TextEditingController(text: widget.pessoa?.telefone);

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    super.dispose();
  }

  Future<void> _salvar() {
    final telefone = apenasDigitos(_telefone.text);
    return ref
        .read(repositorioProvider)
        .salvarPessoa(
          id: widget.pessoa?.id,
          nome: _nome.text.trim(),
          telefone: telefone.isEmpty ? null : telefone,
        );
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    final confirmou = await confirmarExclusao(
      context,
      'A pessoa sai da lista. Os lançamentos dela são mantidos.',
    );
    if (!confirmou) return;
    await repositorio.removerPessoa(widget.pessoa!.id);
    navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Formulario(
      titulo: widget.pessoa == null ? 'Nova pessoa' : 'Pessoa',
      chave: _chave,
      aoSalvar: _salvar,
      aoExcluir: widget.pessoa == null ? null : _excluir,
      campos: [
        TextFormField(
          controller: _nome,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nome'),
          validator: (texto) => texto!.trim().isEmpty ? 'Informe o nome' : null,
        ),
        TextFormField(
          controller: _telefone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'WhatsApp com DDD (opcional)',
          ),
          validator: (texto) {
            final digitos = apenasDigitos(texto!);
            if (texto.trim().isEmpty) return null;
            return digitos.length == 10 || digitos.length == 11
                ? null
                : 'Informe DDD e número, sem o 55';
          },
        ),
      ],
    );
  }
}
