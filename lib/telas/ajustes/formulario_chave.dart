import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../comum/componentes.dart';

const tiposDeChave = ['CPF', 'CNPJ', 'Telefone', 'E-mail', 'Chave aleatória'];

class FormularioChave extends ConsumerStatefulWidget {
  const FormularioChave({super.key, this.chave});

  final ChavePix? chave;

  @override
  ConsumerState<FormularioChave> createState() => _FormularioChaveState();
}

class _FormularioChaveState extends ConsumerState<FormularioChave> {
  final _formulario = GlobalKey<FormState>();
  late final _apelido = TextEditingController(text: widget.chave?.apelido);
  late final _chave = TextEditingController(text: widget.chave?.chave);
  late String? _tipo = widget.chave?.tipo;
  late bool _padrao = widget.chave?.padrao ?? false;
  late final _titular = TextEditingController(text: widget.chave?.titular);
  late final _cidade = TextEditingController(text: widget.chave?.cidade);

  @override
  void dispose() {
    _apelido.dispose();
    _titular.dispose();
    _cidade.dispose();
    _chave.dispose();
    super.dispose();
  }

  Future<void> _salvar() => ref
      .read(repositorioProvider)
      .salvarChave(
        id: widget.chave?.id,
        apelido: _apelido.text.trim(),
        tipo: _tipo!,
        chave: _chave.text.trim(),
        padrao: _padrao,
        titular: _ouNulo(_titular),
        cidade: _ouNulo(_cidade),
      );

  static String? _ouNulo(TextEditingController controle) {
    final texto = controle.text.trim();
    return texto.isEmpty ? null : texto;
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    if (!await confirmarExclusao(context, 'A chave será apagada.')) return;
    await repositorio.excluirChave(widget.chave!.id);
    navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Formulario(
      titulo: widget.chave == null ? 'Nova chave Pix' : 'Chave Pix',
      chave: _formulario,
      aoSalvar: _salvar,
      aoExcluir: widget.chave == null ? null : _excluir,
      campos: [
        TextFormField(
          controller: _apelido,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Apelido (ex.: Banco principal)',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe um apelido' : null,
        ),
        DropdownButtonFormField<String>(
          initialValue: _tipo,
          decoration: const InputDecoration(labelText: 'Tipo'),
          items: [
            for (final tipo in tiposDeChave)
              DropdownMenuItem(value: tipo, child: Text(tipo)),
          ],
          onChanged: (tipo) => setState(() => _tipo = tipo),
          validator: (tipo) => tipo == null ? 'Escolha o tipo' : null,
        ),
        TextFormField(
          controller: _chave,
          maxLength: 140,
          autocorrect: false,
          decoration: const InputDecoration(labelText: 'Chave'),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe a chave' : null,
        ),
        TextFormField(
          controller: _titular,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nome do titular (para o Copia e Cola)',
          ),
        ),
        TextFormField(
          controller: _cidade,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Cidade do titular (para o Copia e Cola)',
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Usar como padrão'),
          value: _padrao,
          onChanged: (valor) => setState(() => _padrao = valor),
        ),
      ],
    );
  }
}
