import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/rateio.dart';
import '../comum/componentes.dart';
import '../pessoas/formulario_pessoa.dart';
import 'campo_cotas.dart';

class FormularioGrupo extends ConsumerStatefulWidget {
  const FormularioGrupo({super.key, this.grupo, this.membros = const []});

  final Grupo? grupo;
  final List<Cota> membros;

  @override
  ConsumerState<FormularioGrupo> createState() => _FormularioGrupoState();
}

class _FormularioGrupoState extends ConsumerState<FormularioGrupo> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.grupo?.nome);
  late final _cotas = <int, int>{
    for (final membro in widget.membros) membro.pessoaId: membro.pessoas,
  };

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    if (!await confirmarExclusao(
      context,
      'O grupo será apagado. Os gastos e cobranças continuam em Contas.',
    )) {
      return;
    }
    await repositorio.excluirGrupo(widget.grupo!.id);
    navegador
      ..pop()
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.ativo || _cotas.containsKey(p.id))
        .toList();
    return Formulario(
      titulo: widget.grupo == null ? 'Novo grupo' : 'Editar grupo',
      chave: _chave,
      aoSalvar: () => ref
          .read(repositorioProvider)
          .salvarGrupo(
            id: widget.grupo?.id,
            nome: _nome.text.trim(),
            membros: [
              for (final e in _cotas.entries)
                Cota(pessoaId: e.key, pessoas: e.value),
            ],
          ),
      aoExcluir: widget.grupo == null ? null : _excluir,
      campos: [
        TextFormField(
          controller: _nome,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nome (ex.: Viagem para Jeri)',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe o nome' : null,
        ),
        FormField<void>(
          validator: (_) => _cotas.keys.any(
                (id) => pessoas.any((p) => p.id == id && !p.ehEu),
              )
              ? null
              : 'Inclua pelo menos uma pessoa além de você',
          builder: (campo) => InputDecorator(
            decoration: InputDecoration(
              labelText: 'Quem participa',
              errorText: campo.errorText,
            ),
            child: CampoCotas(
              pessoas: pessoas,
              cotas: _cotas,
              aoMudar: () => setState(() {}),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => abrirTela(context, const FormularioPessoa()),
          icon: const Icon(Icons.person_add),
          label: const Text('Cadastrar nova pessoa'),
        ),
      ],
    );
  }
}
