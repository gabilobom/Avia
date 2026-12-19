import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../comum/campo_de_valor.dart';
import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/modelos.dart';
import '../../dominio/parcelamento.dart';
import '../../dominio/rateio.dart';
import '../comum/campo_categoria.dart';
import '../comum/campo_conta.dart';
import '../comum/componentes.dart';
import '../comum/campo_cartao.dart';
import 'contador_de_cotas.dart';
import '../comum/larguras.dart';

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
  late int? _cartaoId = switch (ref.read(cartoesProvider).value) {
    [final unico] => unico.id,
    _ => null,
  };
  late DateTime? _vencimento = vencimentoNoCartao(_cartao, _data);

  CartaoDeCredito? get _cartao => (ref.read(cartoesProvider).value ?? const [])
      .where((c) => c.id == _cartaoId)
      .firstOrNull;
  int? _categoriaId;
  int? _pagadorId;
  int? _contaId;

  bool get _euPaguei =>
      _pagadorId == null ||
      widget.grupo.membros.any(
        (m) => m.pessoa.id == _pagadorId && m.pessoa.ehEu,
      );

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
    if (!_euPaguei) {
      await repositorio.registrarPagamentoDeGrupo(
        grupoId: widget.grupo.grupo.id,
        pagadorId: _pagadorId!,
        descricao: _descricao.text.trim(),
        valor: lerCentavos(_valor.text)!,
        data: _data!,
        partes: _partes(),
      );
      return;
    }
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
        cartaoId: _euPaguei ? _cartaoId : null,
        contaId: _cartaoId == null ? _contaId : null,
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
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(
            labelText: 'Valor total',
            prefixText: 'R\$ ',
          ),
          onChanged: (_) => setState(() {}),
          validator: (texto) =>
              (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe um valor' : null,
        ),
        DropdownButtonFormField<int?>(
          initialValue: _pagadorId,
          decoration: const InputDecoration(labelText: 'Quem pagou'),
          items: [
            const DropdownMenuItem(value: null, child: Text('Eu')),
            for (final membro in widget.grupo.membros)
              if (!membro.pessoa.ehEu)
                DropdownMenuItem(
                  value: membro.pessoa.id,
                  child: Text(membro.pessoa.nome),
                ),
          ],
          onChanged: (id) => setState(() => _pagadorId = id),
        ),
        if (_euPaguei)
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
          aoMudar: (data) => setState(() {
            _data = data;
            _vencimento = vencimentoNoCartao(_cartao, data) ?? _vencimento;
          }),
        ),
        if (_euPaguei) ...[
          CampoData(
            rotulo: 'Receber até',
            data: _vencimento,
            aoMudar: (data) => setState(() => _vencimento = data),
          ),
          CampoCartao(
            id: _cartaoId,
            aoMudar: (cartao) => setState(() {
              _cartaoId = cartao?.id;
              _vencimento = vencimentoNoCartao(cartao, _data) ?? _vencimento;
            }),
          ),
          if (_cartaoId == null)
            CampoConta(
              id: _contaId,
              aoMudar: (id) => setState(() => _contaId = id),
              ajuda: 'Desconta do saldo dessa conta',
            ),
          CampoCategoria(
            id: _categoriaId,
            aoMudar: (id) => setState(() => _categoriaId = id),
          ),
        ],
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
              runSpacing: espacoEntreLinhas(context),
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
          _euPaguei
              ? 'Dividido por $total pessoa(s). Salvar já cria as cobranças.'
              : 'Dividido por $total pessoa(s). O acerto aparece no grupo.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
