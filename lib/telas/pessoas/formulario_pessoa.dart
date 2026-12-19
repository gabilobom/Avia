import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/codigo.dart';
import '../../dominio/pix.dart';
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
  late final _pix = TextEditingController(text: widget.pessoa?.chavePix);
  late final _email = TextEditingController(text: widget.pessoa?.email);

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _pix.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _salvar() {
    final telefone = apenasDigitos(_telefone.text);
    final email = _email.text.trim().toLowerCase();
    return ref
        .read(repositorioProvider)
        .salvarPessoa(
          id: widget.pessoa?.id,
          nome: _nome.text.trim(),
          telefone: telefone.isEmpty ? null : telefone,
          chavePix: _pix.text.trim().isEmpty ? null : _pix.text.trim(),
          email: email.isEmpty ? null : email,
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
        TextFormField(
          controller: _pix,
          decoration: const InputDecoration(
            labelText: 'Chave Pix (opcional)',
            helperText: 'Para pagar esta pessoa direto pelo app',
            prefixIcon: Icon(Icons.pix),
          ),
          validator: (texto) => validarPixDePagamento(texto!),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'E-mail do usuário (opcional)',
            helperText: 'O mesmo com que a pessoa entra no Avia!, para ela ver as contas',
            prefixIcon: Icon(Icons.alternate_email),
          ),
          validator: (texto) {
            final valor = texto!.trim();
            if (valor.isEmpty) return null;
            final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                .hasMatch(valor);
            return valido ? null : 'Informe um e-mail válido';
          },
        ),
      ],
    );
  }
}
