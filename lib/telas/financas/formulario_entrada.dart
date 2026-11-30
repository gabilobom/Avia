import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../comum/componentes.dart';

class FormularioEntrada extends ConsumerStatefulWidget {
  const FormularioEntrada({super.key, this.entrada});

  final Entrada? entrada;

  @override
  ConsumerState<FormularioEntrada> createState() => _FormularioEntradaState();
}

class _FormularioEntradaState extends ConsumerState<FormularioEntrada> {
  final _chave = GlobalKey<FormState>();
  late final _descricao = TextEditingController(
    text: widget.entrada?.descricao,
  );
  late final _valor = TextEditingController(
    text: switch (widget.entrada?.valor) {
      final int centavos => centavosParaCampo(centavos),
      null => '',
    },
  );
  late DateTime? _data = widget.entrada?.data ?? ref.read(hojeProvider);

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entrada = widget.entrada;
    return Formulario(
      titulo: entrada == null ? 'Nova entrada' : 'Entrada',
      chave: _chave,
      aoSalvar: () => ref
          .read(repositorioProvider)
          .salvarEntrada(
            id: entrada?.id,
            descricao: _descricao.text.trim(),
            valor: lerCentavos(_valor.text)!,
            data: _data!,
          ),
      aoExcluir: entrada == null
          ? null
          : () async {
              final navegador = Navigator.of(context);
              final repositorio = ref.read(repositorioProvider);
              if (!await confirmarExclusao(
                context,
                'A entrada será apagada.',
              )) {
                return;
              }
              await repositorio.excluirEntrada(entrada.id);
              navegador.pop();
            },
      campos: [
        TextFormField(
          controller: _descricao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'De onde vem (ex.: Salário)',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe a descrição' : null,
        ),
        TextFormField(
          controller: _valor,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Valor',
            prefixText: 'R\$ ',
          ),
          validator: (texto) =>
              (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe um valor' : null,
        ),
        CampoData(
          rotulo: 'Data',
          data: _data,
          aoMudar: (data) => setState(() => _data = data),
        ),
      ],
    );
  }
}
