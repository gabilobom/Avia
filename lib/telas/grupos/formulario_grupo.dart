import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';
import '../pessoas/formulario_pessoa.dart';
import 'contador_de_cotas.dart';
import '../comum/larguras.dart';

class FormularioGrupo extends ConsumerStatefulWidget {
  const FormularioGrupo({super.key, this.grupo});

  final GrupoComMembros? grupo;

  @override
  ConsumerState<FormularioGrupo> createState() => _FormularioGrupoState();
}

class _FormularioGrupoState extends ConsumerState<FormularioGrupo> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.grupo?.grupo.nome);
  late final Map<int, int> _cotas = {
    for (final membro in widget.grupo?.membros ?? const <Membro>[])
      membro.pessoa.id: membro.cotas,
  };

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    final confirmou = await confirmarExclusao(
      context,
      'O grupo é apagado. Os gastos e cobranças continuam em Contas.',
    );
    if (!confirmou) return;
    await repositorio.excluirGrupo(widget.grupo!.grupo.id);
    navegador
      ..pop()
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.ativo || _cotas.containsKey(p.id))
        .toList();
    final total = _cotas.values.fold(0, (a, b) => a + b);

    return Formulario(
      titulo: widget.grupo == null ? 'Novo grupo' : 'Editar grupo',
      chave: _chave,
      aoSalvar: () => ref
          .read(repositorioProvider)
          .salvarGrupo(
            id: widget.grupo?.grupo.id,
            nome: _nome.text.trim(),
            cotasPorPessoa: _cotas,
          ),
      aoExcluir: widget.grupo == null ? null : _excluir,
      campos: [
        TextFormField(
          controller: _nome,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nome do grupo (ex.: Viagem de dezembro)',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe o nome do grupo' : null,
        ),
        FormField<void>(
          validator: (_) =>
              _cotas.keys.any((id) => pessoas.any((p) => p.id == id && !p.ehEu))
              ? null
              : 'Escolha pelo menos uma pessoa além de você',
          builder: (campo) => InputDecorator(
            decoration: InputDecoration(
              labelText: 'Quem participa',
              errorText: campo.errorText,
              errorMaxLines: 2,
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: espacoEntreLinhas(context),
              children: [
                for (final pessoa in pessoas)
                  FilterChip(
                    label: Text(pessoa.nome),
                    selected: _cotas.containsKey(pessoa.id),
                    onSelected: (marcada) => setState(() {
                      if (marcada) {
                        _cotas[pessoa.id] = 1;
                      } else {
                        _cotas.remove(pessoa.id);
                      }
                    }),
                  ),
              ],
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => abrirTela(context, const FormularioPessoa()),
          icon: const Icon(Icons.person_add),
          label: const Text('Cadastrar nova pessoa'),
        ),
        for (final pessoa in pessoas)
          if (_cotas[pessoa.id] case final cotas?)
            ContadorDeCotas(
              key: ValueKey(pessoa.id),
              nome: pessoa.nome,
              cotas: cotas,
              aoMudar: (valor) => setState(() => _cotas[pessoa.id] = valor),
            ),
        if (_cotas.isNotEmpty)
          Text(
            'Total no grupo: $total pessoa(s)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
      ],
    );
  }
}
