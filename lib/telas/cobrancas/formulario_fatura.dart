import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/recorrencia.dart';
import '../ajustes/tela_cartoes.dart';
import '../captura/secao_de_anexos.dart';
import '../comum/campo_de_valor.dart';
import '../comum/componentes.dart';

/// Lança só o total da fatura do mês, para quem não quer cadastrar compra por
/// compra.
class FormularioFatura extends ConsumerStatefulWidget {
  const FormularioFatura({super.key, this.cartaoId, this.competencia});

  final int? cartaoId;

  /// Mês da fatura (AAAA-MM). Nulo abre no mês escolhido no app.
  final String? competencia;

  @override
  ConsumerState<FormularioFatura> createState() => _FormularioFaturaState();
}

class _FormularioFaturaState extends ConsumerState<FormularioFatura> {
  final _chave = GlobalKey<FormState>();
  final _valor = TextEditingController();
  late int? _cartaoId = widget.cartaoId;
  late DateTime _mes = widget.competencia == null
      ? ref.read(mesProvider)
      : DateTime.parse('${widget.competencia}-01');
  bool _paga = false;
  List<AnexoEscolhido> _anexos = const [];

  String get _competencia => competenciaDe(_mes);

  @override
  void initState() {
    super.initState();
    final meus = _meusCartoes(ref.read(cartoesProvider).value);
    if (_cartaoId == null && meus.length == 1) _cartaoId = meus.single.id;
    _preencher();
  }

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  /// O cartão de outra pessoa não vira conta minha a pagar.
  List<CartaoDeCredito> _meusCartoes(List<CartaoDeCredito>? todos) => [
    for (final c in todos ?? const <CartaoDeCredito>[])
      if (c.pessoaId == null) c,
  ];

  Boleto? get _fatura =>
      (ref.read(boletosProvider).value ?? const <BoletoDetalhado>[])
          .map((b) => b.boleto)
          .where(
            (b) => b.cartaoId == _cartaoId && b.competencia == _competencia,
          )
          .firstOrNull;

  /// Fatura já lançada abre com o valor que ela tem.
  void _preencher() {
    final fatura = _cartaoId == null ? null : _fatura;
    final valor = fatura?.valorCentavos;
    _valor.text = fatura?.valorDigitado == true && valor != null
        ? centavosParaCampo(valor)
        : '';
  }

  int get _somaDasCompras =>
      (ref.watch(parcelasProvider).value ?? const <ParcelaDaCompra>[])
          .where(
            (p) =>
                p.compra.cartaoId == _cartaoId &&
                p.parcela.competencia == _competencia,
          )
          .fold(0, (soma, p) => soma + p.parcela.valor);

  Future<void> _gravar(int? valor, {bool paga = false}) async {
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    final cartao = _meusCartoes(ref.read(cartoesProvider).value)
        .singleWhere((c) => c.id == _cartaoId);
    await repositorio.lancarFatura(
      cartao: cartao,
      competencia: _competencia,
      valor: valor,
      pagoEm: paga ? hoje : null,
      anexos: valor == null ? const [] : _anexos,
    );
    await repositorio.gerarRecorrencias(hoje);
  }

  Future<void> _voltarParaASoma() async {
    final navegador = Navigator.of(context);
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await _gravar(null);
      navegador.pop();
    } on AlteracaoNaoPermitida catch (erro) {
      mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
    }
  }

  void _mudarMes(int passo) => setState(() {
    _mes = DateTime(_mes.year, _mes.month + passo);
    _preencher();
  });

  @override
  Widget build(BuildContext context) {
    final cartoes = _meusCartoes(ref.watch(cartoesProvider).value);
    ref.watch(boletosProvider);
    if (cartoes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fatura do mês')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                const Text(
                  'Cadastre um cartão seu para lançar a fatura dele.',
                  textAlign: TextAlign.center,
                ),
                FilledButton.icon(
                  onPressed: () => abrirTela(context, const FormularioCartao()),
                  icon: const Icon(Icons.add_card),
                  label: const Text('Novo cartão'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final fatura = _cartaoId == null ? null : _fatura;
    final jaPaga = fatura?.pagoEm != null;
    final cartao = cartoes.where((c) => c.id == _cartaoId).firstOrNull;
    final soma = _somaDasCompras;
    return Formulario(
      titulo: 'Fatura do mês',
      chave: _chave,
      aoSalvar: () => _gravar(lerCentavos(_valor.text), paga: _paga),
      campos: [
        const Text(
          'Lance só o total que veio na fatura, sem cadastrar as compras.',
        ),
        DropdownButtonFormField<int>(
          key: ValueKey(cartoes.length),
          initialValue: cartao?.id,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Cartão'),
          items: [
            for (final c in cartoes)
              DropdownMenuItem(value: c.id, child: Text(c.nome)),
          ],
          validator: (id) => id == null ? 'Escolha o cartão' : null,
          onChanged: (id) => setState(() {
            _cartaoId = id;
            _preencher();
          }),
        ),
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Fatura de',
            helperText: cartao == null
                ? null
                : 'Vence em '
                      '${formatarData(fatura?.vencimento ?? dataNaCompetencia(_competencia, cartao.vencimento))}',
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Fatura anterior',
                onPressed: () => _mudarMes(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '${nomeDoMes(_mes)} de ${_mes.year}',
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: 'Próxima fatura',
                onPressed: () => _mudarMes(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        TextFormField(
          controller: _valor,
          enabled: !jaPaga,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: InputDecoration(
            labelText: 'Total da fatura',
            prefixText: 'R\$ ',
            helperMaxLines: 3,
            helperText: soma <= 0
                ? null
                : 'As compras já lançadas somam ${formatarCentavos(soma)}. '
                      'O total digitado vale no lugar da soma.',
          ),
          validator: (texto) => jaPaga
              ? 'Esta fatura já está paga. Desmarque o pagamento para mudar.'
              : (lerCentavos(texto!) ?? 0) <= 0
              ? 'Informe o total'
              : null,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Já paguei'),
          value: _paga || jaPaga,
          onChanged: jaPaga ? null : (valor) => setState(() => _paga = valor),
        ),
        // Fatura que já existe guarda o anexo na hora; a nova, ao salvar.
        if (fatura != null)
          SecaoDeAnexos(boletoId: fatura.id, rotulo: rotuloDoBoletoDaFatura),
        if (fatura == null || _anexos.isNotEmpty)
          AnexosDaContaNova(
            anexos: _anexos,
            aoMudar: (anexos) => setState(() => _anexos = anexos),
            rotulo: rotuloDoBoletoDaFatura,
          ),
        if (fatura != null && fatura.valorDigitado && !jaPaga)
          OutlinedButton.icon(
            onPressed: _voltarParaASoma,
            icon: const Icon(Icons.functions),
            label: Text(
              soma > 0 ? 'Voltar a somar as compras' : 'Apagar esta fatura',
            ),
          ),
      ],
    );
  }
}
