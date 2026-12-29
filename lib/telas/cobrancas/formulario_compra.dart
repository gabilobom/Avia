import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../comum/campo_de_valor.dart';
import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/modelos.dart';
import '../../dominio/parcelamento.dart';
import '../comum/campo_categoria.dart';
import '../comum/componentes.dart';
import '../comum/campo_cartao.dart';
import '../comum/campo_conta.dart';
import '../comum/larguras.dart';
import 'formulario_fatura.dart';

class FormularioCompra extends ConsumerStatefulWidget {
  const FormularioCompra({
    super.key,
    this.modelo,
    this.cartaoId,
    this.pessoaId,
    this.descricaoInicial,
    this.valorInicial,
    this.mensalInicial = false,
  });

  final CobrancaDetalhada? modelo;
  final int? cartaoId;
  final int? pessoaId;

  /// Preenchidos quando a compra nasce de uma conta a pagar que a pessoa
  /// decidiu lançar no cartão.
  final String? descricaoInicial;
  final int? valorInicial;
  final bool mensalInicial;

  @override
  ConsumerState<FormularioCompra> createState() => _FormularioCompraState();
}

class _FormularioCompraState extends ConsumerState<FormularioCompra> {
  final _chave = GlobalKey<FormState>();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  final _parcelas = TextEditingController(text: '1');
  final _valores = <int, TextEditingController>{};
  final _escolhidas = <int>[];
  bool _partesIguais = true;
  bool _euEntro = false;
  late bool _mensal = widget.mensalInicial;
  bool _valorPorParcela = false;
  int? _categoriaId;
  int? _contaId;
  late DateTime? _dataCompra = ref.read(hojeProvider);
  late int? _cartaoId =
      widget.cartaoId ??
      switch (ref.read(cartoesProvider).value) {
        [final unico] => unico.id,
        _ => null,
      };
  late DateTime? _vencimento = vencimentoNoCartao(_cartao, _dataCompra);

  CartaoDeCredito? get _cartao => (ref.read(cartoesProvider).value ?? const [])
      .where((c) => c.id == _cartaoId)
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    if (widget.pessoaId case final id?) _escolhidas.add(id);
    if (widget.descricaoInicial case final texto?) _descricao.text = texto;
    if (widget.valorInicial case final centavos?) {
      _valor.text = centavosParaCampo(centavos);
    }
    final modelo = widget.modelo;
    if (modelo == null) return;
    final compra = modelo.compra;
    _descricao.text = compra.descricao;
    _valor.text = centavosParaCampo(compra.valorTotal);
    _parcelas.text = '${compra.qtdParcelas}';
    _categoriaId = compra.categoriaId;
    _cartaoId = compra.cartaoId;
    _contaId = compra.contaId;
    final porPessoa = <int, int>{};
    for (final CobrancaDetalhada item
        in ref.read(cobrancasProvider).value ?? const []) {
      if (item.compra.id != compra.id) continue;
      porPessoa.update(
        item.pessoa.id,
        (s) => s + item.cobranca.valor,
        ifAbsent: () => item.cobranca.valor,
      );
    }
    _partesIguais = false;
    for (final parte in porPessoa.entries) {
      _escolhidas.add(parte.key);
      _valores[parte.key] = TextEditingController(
        text: centavosParaCampo(parte.value),
      );
    }
  }

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    _parcelas.dispose();
    for (final controle in _valores.values) {
      controle.dispose();
    }
    super.dispose();
  }

  int? get _quantidade {
    if (_mensal) return 1;
    final numero = int.tryParse(_parcelas.text.trim());
    return numero != null && numero >= 1 && numero <= maximoDeParcelas
        ? numero
        : null;
  }

  int? _totalCompra() {
    final digitado = lerCentavos(_valor.text);
    if (digitado == null || digitado <= 0) return null;
    if (_mensal || !_valorPorParcela) return digitado;
    final quantidade = _quantidade;
    if (quantidade == null) return null;
    return digitado * quantidade;
  }

  /// Lista de quem me deve. Vazia quer dizer compra toda minha, que é o caso
  /// mais comum no meu próprio cartão.
  List<Parte>? _partes() {
    final total = _totalCompra();
    if (total == null || total <= 0) return null;
    if (_escolhidas.isEmpty) return const [];
    final List<int> valores;
    if (_partesIguais) {
      valores = dividirEmPartes(
        total,
        _escolhidas.length + (_euEntro ? 1 : 0),
      ).take(_escolhidas.length).toList();
    } else {
      final fator = !_mensal && _valorPorParcela ? (_quantidade ?? 1) : 1;
      valores = [
        for (final id in _escolhidas)
          (lerCentavos(_valores[id]?.text ?? '') ?? 0) * fator,
      ];
    }
    final soma = valores.fold(0, (a, b) => a + b);
    if (valores.any((v) => v <= 0) || soma > total) return null;
    return [
      for (final (i, id) in _escolhidas.indexed)
        Parte(pessoaId: id, valor: valores[i]),
    ];
  }

  Future<void> _salvar() async {
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    await repositorio.criarCompra(
      DadosCompra(
        descricao: _descricao.text.trim(),
        valorTotal: _totalCompra()!,
        quantidade: _quantidade!,
        dataCompra: _dataCompra!,
        primeiroVencimento: _vencimento!,
        partes: _partes()!,
        mensal: _mensal,
        categoriaId: _categoriaId,
        cartaoId: _cartaoId,
        contaId: _contaId,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);
  }

  String? _resumo(List<Pessoa> pessoas) {
    final partes = _partes();
    final quantidade = _quantidade;
    final total = _totalCompra();
    if (partes == null || quantidade == null || total == null) return null;
    final minha = total - partes.fold<int>(0, (soma, p) => soma + p.valor);
    String linha(String nome, int valor) => quantidade == 1
        ? '$nome: ${formatarCentavos(valor)}'
        : '$nome: ${formatarCentavos(valor)} em ${quantidade}x de cerca de '
              '${formatarCentavos(dividirEmPartes(valor, quantidade).first)}';
    return [
      for (final parte in partes)
        linha(
          pessoas.firstWhere((p) => p.id == parte.pessoaId).nome,
          parte.valor,
        ),
      if (minha > 0) linha('Sua parte', minha),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => !p.ehEu && p.ativo)
        .toList();
    final resumo = _resumo(pessoas);

    return Formulario(
      titulo: widget.modelo == null ? 'Nova compra' : 'Duplicar compra',
      chave: _chave,
      aoSalvar: _salvar,
      campos: [
        if (widget.modelo == null &&
            (ref.watch(cartoesProvider).value ?? const []).any(
              (c) => c.pessoaId == null,
            ))
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pushReplacement(
              rotaDaTela(context, FormularioFatura(cartaoId: widget.cartaoId)),
            ),
            icon: const Icon(Icons.request_quote),
            label: const Text('Lançar só o total da fatura'),
          ),
        TextFormField(
          controller: _descricao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'O que foi comprado'),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe a descrição' : null,
        ),
        TextFormField(
          controller: _valor,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: InputDecoration(
            labelText: _mensal
                ? 'Valor por mês'
                : _valorPorParcela && (_quantidade ?? 1) > 1
                ? 'Valor da parcela'
                : 'Valor total',
            prefixText: 'R\$ ',
          ),
          onChanged: (_) => setState(() {}),
          validator: (texto) =>
              (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe um valor' : null,
        ),
        if (!_mensal && (_quantidade ?? 1) > 1)
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Valor total')),
              ButtonSegment(value: true, label: Text('Valor da parcela')),
            ],
            selected: {_valorPorParcela},
            onSelectionChanged: (escolha) =>
                setState(() => _valorPorParcela = escolha.single),
          ),
        CampoCategoria(
          id: _categoriaId,
          aoMudar: (id) => setState(() => _categoriaId = id),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Repetir todo mês'),
          subtitle: const Text(
            'Assinaturas sem fim definido (gera até o próximo mês)',
          ),
          value: _mensal,
          onChanged: (valor) => setState(() {
            _mensal = valor;
            if (valor) _valorPorParcela = false;
          }),
        ),
        if (!_mensal)
          TextFormField(
            controller: _parcelas,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Parcelas'),
            onChanged: (_) => setState(() {}),
            validator: (_) =>
                _quantidade == null ? 'De 1 a $maximoDeParcelas' : null,
          ),
        CampoData(
          rotulo: 'Data da compra',
          data: _dataCompra,
          aoMudar: (data) => setState(() {
            _dataCompra = data;
            _vencimento = vencimentoNoCartao(_cartao, data) ?? _vencimento;
          }),
        ),
        CampoData(
          rotulo: _mensal
              ? 'Receber a 1ª cobrança até'
              : 'Receber a 1ª parcela até',
          data: _vencimento,
          aoMudar: (data) => setState(() => _vencimento = data),
        ),
        CampoCartao(
          id: _cartaoId,
          aoMudar: (cartao) => setState(() {
            _cartaoId = cartao?.id;
            _vencimento =
                vencimentoNoCartao(cartao, _dataCompra) ?? _vencimento;
          }),
        ),
        if (_cartaoId == null)
          CampoConta(
            id: _contaId,
            aoMudar: (id) => setState(() => _contaId = id),
            ajuda: 'Débito, Pix ou dinheiro',
          ),
        FormField<void>(
          validator: (_) =>
              _partes() == null ? 'Confira os valores da divisão' : null,
          builder: (campo) => InputDecorator(
            decoration: InputDecoration(
              labelText: 'Quem vai me pagar',
              errorText: campo.errorText,
              helperText: pessoas.isEmpty
                  ? 'Cadastre alguém na aba Pessoas'
                  : _escolhidas.isEmpty
                  ? 'Ninguém: a compra é toda sua'
                  : null,
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: espacoEntreLinhas(context),
              children: [
                for (final pessoa in pessoas)
                  FilterChip(
                    label: Text(pessoa.nome),
                    selected: _escolhidas.contains(pessoa.id),
                    onSelected: (marcada) => setState(() {
                      if (marcada) {
                        _escolhidas.add(pessoa.id);
                        _valores.putIfAbsent(
                          pessoa.id,
                          TextEditingController.new,
                        );
                      } else {
                        _escolhidas.remove(pessoa.id);
                      }
                    }),
                  ),
              ],
            ),
          ),
        ),
        if (_escolhidas.isNotEmpty)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dividir em partes iguais'),
            value: _partesIguais,
            onChanged: (valor) => setState(() => _partesIguais = valor),
          ),
        if (_escolhidas.isEmpty)
          const SizedBox.shrink()
        else if (_partesIguais)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Eu também entro na divisão'),
            value: _euEntro,
            onChanged: (valor) => setState(() => _euEntro = valor),
          )
        else
          for (final id in _escolhidas)
            TextFormField(
              key: ValueKey(id),
              controller: _valores[id],
              keyboardType: tecladoDeValor,
              inputFormatters: formatoDeValor,
              decoration: InputDecoration(
                labelText:
                    !_mensal && _valorPorParcela && (_quantidade ?? 1) > 1
                    ? 'Parte por parcela de ${pessoas.where((p) => p.id == id).firstOrNull?.nome ?? ''}'
                    : 'Parte de ${pessoas.where((p) => p.id == id).firstOrNull?.nome ?? ''}',
                prefixText: 'R\$ ',
              ),
              onChanged: (_) => setState(() {}),
            ),
        if (resumo != null) Text(resumo),
      ],
    );
  }
}
