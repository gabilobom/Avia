import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/repositorio.dart';
import '../../dominio/modelos.dart';
import '../../dominio/parcelamento.dart';
import '../../dominio/rateio.dart';
import '../comum/campo_categoria.dart';
import '../comum/componentes.dart';
import 'contador_de_cotas.dart';

class FormularioGasto extends ConsumerStatefulWidget {
  const FormularioGasto({super.key, required this.grupo});

  final GrupoComMembros grupo;

  @override
  ConsumerState<FormularioGasto> createState() => _FormularioGastoState();
}

class _FormularioGastoState extends ConsumerState<FormularioGasto> {
  final _chave = GlobalKey<FormState>();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  final _parcelas = TextEditingController(text: '1');
  late final Map<int, int> _cotas = {
    for (final membro in widget.grupo.membros) membro.pessoa.id: membro.cotas,
  };
  late final Set<int> _participam = _cotas.keys.toSet();
  late DateTime? _data = ref.read(hojeProvider);
  DateTime? _vencimento;
  int? _categoriaId;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    _parcelas.dispose();
    super.dispose();
  }

  int? get _quantidade {
    final numero = int.tryParse(_parcelas.text.trim());
    return numero != null && numero >= 1 && numero <= maximoDeParcelas
        ? numero
        : null;
  }

  Map<int, int> _partes() {
    final ordem = [
      for (final m in widget.grupo.membros)
        if (!m.pessoa.ehEu && _participam.contains(m.pessoa.id)) m.pessoa.id,
      for (final m in widget.grupo.membros)
        if (m.pessoa.ehEu && _participam.contains(m.pessoa.id)) m.pessoa.id,
    ];
    final valores = dividirPorCotas(lerCentavos(_valor.text) ?? 0, [
      for (final id in ordem) _cotas[id]!,
    ]);
    return {for (final (i, id) in ordem.indexed) id: valores[i]};
  }

  Future<void> _salvar() async {
    final repositorio = ref.read(repositorioProvider);
    final eu = widget.grupo.membros
        .where((m) => m.pessoa.ehEu)
        .map((m) => m.pessoa.id)
        .toSet();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: _descricao.text.trim(),
        valorTotal: lerCentavos(_valor.text)!,
        quantidade: _quantidade!,
        dataCompra: _data!,
        primeiroVencimento: _vencimento!,
        categoriaId: _categoriaId,
        grupoId: widget.grupo.grupo.id,
        partes: [
          for (final parte in _partes().entries)
            if (!eu.contains(parte.key) && parte.value > 0)
              Parte(pessoaId: parte.key, valor: parte.value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final partes = _partes();
    final total = _participam.fold(0, (soma, id) => soma + _cotas[id]!);

    return Formulario(
      titulo: 'Novo gasto',
      chave: _chave,
      aoSalvar: _salvar,
      campos: [
        TextFormField(
          controller: _descricao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Gasto (ex.: Hospedagem)',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe o gasto' : null,
        ),
        TextFormField(
          controller: _valor,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Valor total',
            prefixText: 'R\$ ',
          ),
          onChanged: (_) => setState(() {}),
          validator: (texto) =>
              (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe um valor' : null,
        ),
        TextFormField(
          controller: _parcelas,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Parcelas'),
          validator: (_) =>
              _quantidade == null ? 'De 1 a $maximoDeParcelas' : null,
        ),
        CampoData(
          rotulo: 'Data do gasto',
          data: _data,
          aoMudar: (data) => setState(() => _data = data),
        ),
        CampoData(
          rotulo: 'Receber até',
          data: _vencimento,
          aoMudar: (data) => setState(() => _vencimento = data),
        ),
        CampoCategoria(
          id: _categoriaId,
          aoMudar: (id) => setState(() => _categoriaId = id),
        ),
        FormField<void>(
          validator: (_) =>
              _participam.any(
                (id) => widget.grupo.membros.any(
                  (m) => m.pessoa.id == id && !m.pessoa.ehEu,
                ),
              )
              ? null
              : 'Marque pelo menos uma pessoa além de você',
          builder: (campo) => InputDecorator(
            decoration: InputDecoration(
              labelText: 'Quem divide este gasto',
              errorText: campo.errorText,
              errorMaxLines: 2,
            ),
            child: Wrap(
              spacing: 8,
              children: [
                for (final membro in widget.grupo.membros)
                  FilterChip(
                    label: Text(membro.pessoa.nome),
                    selected: _participam.contains(membro.pessoa.id),
                    onSelected: (marcada) => setState(() {
                      if (marcada) {
                        _participam.add(membro.pessoa.id);
                      } else {
                        _participam.remove(membro.pessoa.id);
                      }
                    }),
                  ),
              ],
            ),
          ),
        ),
        for (final membro in widget.grupo.membros)
          if (_participam.contains(membro.pessoa.id))
            ContadorDeCotas(
              key: ValueKey(membro.pessoa.id),
              nome: membro.pessoa.nome,
              cotas: _cotas[membro.pessoa.id]!,
              detalhe: formatarCentavos(partes[membro.pessoa.id] ?? 0),
              aoMudar: (valor) =>
                  setState(() => _cotas[membro.pessoa.id] = valor),
            ),
        Text(
          'Dividido por $total pessoa(s). Salvar já cria as cobranças.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
