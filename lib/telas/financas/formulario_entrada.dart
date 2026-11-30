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
  late TipoDeEntrada _tipo = widget.entrada?.tipo ?? TipoDeEntrada.salario;
  late bool _repetir = widget.entrada?.repetir ?? false;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    final entrada = widget.entrada;
    await repositorio.salvarEntrada(
      id: entrada?.id,
      descricao: _descricao.text.trim(),
      valor: lerCentavos(_valor.text)!,
      data: _data!,
      tipo: _tipo,
      repetir: entrada?.serieId != null || entrada?.repetir == _repetir
          ? null
          : _repetir,
    );
    await repositorio.gerarRecorrencias(hoje);
  }

  @override
  Widget build(BuildContext context) {
    final entrada = widget.entrada;
    final copiaDeSerie = entrada?.serieId != null;
    return Formulario(
      titulo: entrada == null ? 'Nova entrada' : 'Entrada',
      chave: _chave,
      aoSalvar: _salvar,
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
        DropdownButtonFormField<TipoDeEntrada>(
          initialValue: _tipo,
          decoration: const InputDecoration(labelText: 'Tipo'),
          items: [
            for (final tipo in TipoDeEntrada.values)
              DropdownMenuItem(value: tipo, child: Text(tipo.rotulo)),
          ],
          onChanged: (tipo) => setState(() => _tipo = tipo!),
        ),
        TextFormField(
          controller: _descricao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'De onde vem (ex.: Salário da empresa)',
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
        if (copiaDeSerie)
          const Text('Esta entrada faz parte de uma repetição mensal.')
        else
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Repetir todo mês'),
            subtitle: Text(
              _tipo == TipoDeEntrada.salario
                  ? 'Avisa no dia em que o salário cai'
                  : 'Cria a entrada do próximo mês sozinha',
            ),
            value: _repetir,
            onChanged: (valor) => setState(() => _repetir = valor),
          ),
      ],
    );
  }
}
