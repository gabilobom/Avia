import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../comum/campo_de_valor.dart';
import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../comum/campo_conta.dart';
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
  late bool? _recebida = widget.entrada == null
      ? null
      : widget.entrada!.recebidoEm != null;
  late Frequencia _frequencia = widget.entrada?.frequencia ?? Frequencia.mensal;
  late int? _contaId = widget.entrada?.contaId;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  bool _recebidaAgora(DateTime hoje) =>
      _recebida ?? (_data != null && !_data!.isAfter(hoje));

  Future<bool?> _perguntarAlcance() => showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('Mudar as próximas também?'),
      content: const Text(
        'Esta entrada se repete. A mudança pode valer só para ela ou '
        'também para as próximas.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: const Text('Só esta'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: const Text('Esta e as próximas'),
        ),
      ],
    ),
  );

  Future<void> _salvar() async {
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    final entrada = widget.entrada;
    final serie =
        entrada?.serieId ?? (entrada?.repetir == true ? entrada?.id : null);
    final valor = lerCentavos(_valor.text)!;
    final descricao = _descricao.text.trim();
    final mudou =
        entrada != null &&
        (entrada.valor != valor ||
            entrada.descricao != descricao ||
            entrada.tipo != _tipo);
    final proximas =
        serie != null && mudou && await _perguntarAlcance() == true;
    if (proximas) {
      await repositorio.atualizarProximasEntradas(
        serieId: serie,
        aPartirDe: entrada.data,
        descricao: descricao,
        valor: valor,
        tipo: _tipo,
      );
    }
    await repositorio.salvarEntrada(
      id: entrada?.id,
      descricao: descricao,
      valor: valor,
      data: _data!,
      tipo: _tipo,
      contaId: Value(_contaId),
      recebidoEm: _recebida == null && entrada != null
          ? const Value.absent()
          : Value(
              _recebidaAgora(hoje)
                  ? (_data!.isAfter(hoje) ? hoje : _data)
                  : null,
            ),
      repetir: entrada?.serieId != null || entrada?.repetir == _repetir
          ? null
          : _repetir,
      frequencia:
          entrada == null ||
              (_repetir &&
                  entrada.serieId == null &&
                  (!entrada.repetir || entrada.frequencia != _frequencia))
          ? _frequencia
          : null,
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
              final serie =
                  entrada.serieId ?? (entrada.repetir ? entrada.id : null);
              final escolha = await showDialog<bool>(
                context: context,
                builder: (dialogo) => AlertDialog(
                  title: const Text('Excluir?'),
                  content: Text(
                    serie == null
                        ? 'A entrada será apagada.'
                        : 'Esta entrada faz parte de uma repetição.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogo),
                      child: const Text('Cancelar'),
                    ),
                    if (serie != null)
                      TextButton(
                        onPressed: () => Navigator.pop(dialogo, true),
                        child: const Text('Todas da repetição'),
                      ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogo, false),
                      child: Text(serie == null ? 'Excluir' : 'Só esta'),
                    ),
                  ],
                ),
              );
              if (escolha == null) return;
              if (escolha && serie != null) {
                await repositorio.excluirSerieDeEntradas(serie);
              } else {
                await repositorio.excluirEntrada(entrada.id);
              }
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
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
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
        CampoConta(
          id: _contaId,
          rotulo: 'Cai em qual conta',
          ajuda: 'Soma no saldo dessa conta quando a entrada é recebida',
          aoMudar: (id) => setState(() => _contaId = id),
        ),
        if (copiaDeSerie)
          const Text('Esta entrada faz parte de uma repetição.')
        else
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Já recebi'),
            subtitle: const Text(
              'Só o que ainda não caiu entra em "A receber no mês"',
            ),
            value: _recebidaAgora(ref.read(hojeProvider)),
            onChanged: (valor) => setState(() => _recebida = valor),
          ),
        DropdownButtonFormField<Frequencia?>(
          key: ValueKey((_repetir, _frequencia)),
          initialValue: _repetir ? _frequencia : null,
          decoration: InputDecoration(
            labelText: 'Repetir',
            helperText: _tipo == TipoDeEntrada.salario
                ? 'Avisa no dia em que o salário cai'
                : 'Cria as próximas entradas sozinha',
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Não repete')),
            for (final frequencia in Frequencia.values)
              DropdownMenuItem(
                value: frequencia,
                child: Text(frequencia.rotulo),
              ),
          ],
          onChanged: (frequencia) => setState(() {
            _repetir = frequencia != null;
            if (frequencia != null) _frequencia = frequencia;
          }),
        ),
      ],
    );
  }
}
