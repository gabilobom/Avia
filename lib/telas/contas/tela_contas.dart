import '../comum/valores.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/modelos.dart';
import '../../dominio/periodo.dart';
import '../../servicos/parcelas_compartilhadas.dart';
import '../boletos/formulario_boleto.dart';
import '../boletos/item_boleto.dart';
import '../busca/tela_busca.dart';
import '../calendario/tela_calendario.dart';
import '../cobrancas/acoes_da_compra.dart';
import '../cobrancas/formulario_compra.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/menu_da_conta.dart';
import '../comum/seletor_de_mes.dart';
import '../financas/formulario_entrada.dart';
import 'formulario_transferencia.dart';

enum FiltroDeContas {
  todas('Tudo', 'Nada em aberto neste mês.'),
  aPagar('A pagar', 'Nada para pagar.'),
  aReceber('A receber', 'Nada a receber.'),
  deOutrasPessoas(
    'De outras pessoas',
    'Nenhuma parcela compartilhada com você.',
  ),
  entradas('Entradas', 'Nenhuma entrada neste mês.'),
  cartoes('Cartões', 'Nenhuma fatura neste mês.'),
  pagas('Pagas', 'Nada pago ou recebido ainda.');

  const FiltroDeContas(this.rotulo, this.vazio);
  final String rotulo;
  final String vazio;
}

class TelaContas extends ConsumerStatefulWidget {
  const TelaContas({super.key});

  @override
  ConsumerState<TelaContas> createState() => _TelaContasState();
}

class _TelaContasState extends ConsumerState<TelaContas> {
  FiltroDeContas _filtro = FiltroDeContas.todas;
  bool _todosOsMeses = false;
  bool _calendario = false;
  int? _pessoaId;
  int? _categoriaId;

  bool _visivel(DateTime data, bool quitado) =>
      _todosOsMeses ||
      noPeriodo(
        data,
        quitado: quitado,
        mes: ref.watch(mesProvider),
        hoje: ref.watch(hojeProvider),
      );

  bool _doBoleto(BoletoDetalhado item) =>
      (_pessoaId == null || item.boleto.responsavelId == _pessoaId) &&
      (_categoriaId == null || item.boleto.categoriaId == _categoriaId);

  bool _daCobranca(CobrancaDetalhada item) =>
      (_pessoaId == null || item.pessoa.id == _pessoaId) &&
      (_categoriaId == null || item.compra.categoriaId == _categoriaId);

  List<(DateTime, Widget)> _itens() {
    final boletos = ref.watch(boletosProvider).value ?? const [];
    final cobrancas = ref.watch(cobrancasProvider).value ?? const [];
    final pagas = _filtro == FiltroDeContas.pagas;
    if (_filtro == FiltroDeContas.entradas) {
      return [
        for (final entrada in ref.watch(entradasProvider).value ?? const [])
          if (_visivel(entrada.data, true) &&
              _pessoaId == null &&
              _categoriaId == null)
            (entrada.data, _ItemEntrada(entrada)),
        // Transferência não é entrada, mas é movimento do mês: fica aqui para
        // dar para conferir o extrato sem procurar em outra tela.
        for (final item in ref.watch(transferenciasProvider).value ?? const [])
          if (_visivel(item.data, true) &&
              _pessoaId == null &&
              _categoriaId == null)
            (
              item.data,
              _ItemTransferencia(
                item,
                key: ValueKey('transferencia ${item.id}'),
              ),
            ),
      ]..sort((a, b) => b.$1.compareTo(a.$1));
    }
    if (_filtro == FiltroDeContas.deOutrasPessoas) {
      final compartilhadas =
          ref.watch(parcelasRecebidasProvider).value ?? const [];
      return [
        for (final item in compartilhadas)
          if (_visivel(item.vencimento, item.quitada) &&
              _pessoaId == null &&
              _categoriaId == null)
            (
              item.vencimento,
              _ItemCompartilhada(
                item,
                key: ValueKey('compartilhada ${item.id}'),
              ),
            ),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
    }
    if (_filtro == FiltroDeContas.cartoes) {
      return [
        for (final item in boletos)
          if (item.ehFatura &&
              _visivel(item.boleto.vencimento, item.boleto.pagoEm != null) &&
              _doBoleto(item))
            (item.boleto.vencimento, _Fatura(item)),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
    }
    final itens = [
      if (_filtro != FiltroDeContas.aReceber)
        for (final item in boletos)
          if ((item.boleto.pagoEm != null) == pagas &&
              _visivel(item.boleto.vencimento, pagas) &&
              _doBoleto(item))
            (
              item.boleto.vencimento,
              ItemBoleto(item, key: ValueKey('boleto ${item.boleto.id}')),
            ),
      if (_filtro != FiltroDeContas.aPagar)
        for (final item in cobrancas)
          if ((item.saldo == 0) == pagas &&
              _visivel(item.cobranca.vencimento, pagas) &&
              _daCobranca(item))
            (
              item.cobranca.vencimento,
              ItemCobranca(item, key: ValueKey('cobranca ${item.cobranca.id}')),
            ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return pagas ? itens.reversed.toList() : itens;
  }

  static const _filtrosRapidos = [
    FiltroDeContas.todas,
    FiltroDeContas.aPagar,
    FiltroDeContas.aReceber,
    FiltroDeContas.pagas,
  ];

  int get _extras =>
      (_filtrosRapidos.contains(_filtro) ? 0 : 1) +
      (_pessoaId != null ? 1 : 0) +
      (_categoriaId != null ? 1 : 0) +
      (_todosOsMeses ? 1 : 0);

  Future<void> _abrirFiltros() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => Consumer(
      builder: (contexto, ref, _) => StatefulBuilder(
        builder: (contexto, atualizar) {
          void mudar(VoidCallback acao) {
            setState(acao);
            atualizar(() {});
          }

          final pessoas = [
            for (final p
                in ref.watch(pessoasProvider).value ?? const <Pessoa>[])
              if (p.ativo) p,
          ];
          final categorias =
              ref.watch(categoriasProvider).value ?? const <Categoria>[];
          final titulo = Theme.of(contexto).textTheme.titleMedium;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text('Mostrar', style: titulo),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final filtro in FiltroDeContas.values)
                        ChoiceChip(
                          key: ValueKey('tipo ${filtro.name}'),
                          label: Text(filtro.rotulo),
                          selected: _filtro == filtro,
                          onSelected: (_) => mudar(() => _filtro = filtro),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Pessoa', style: titulo),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Todas'),
                        selected: _pessoaId == null,
                        onSelected: (_) => mudar(() => _pessoaId = null),
                      ),
                      for (final p in pessoas)
                        ChoiceChip(
                          label: Text(p.ehEu ? 'Eu' : p.nome),
                          selected: _pessoaId == p.id,
                          onSelected: (_) => mudar(() => _pessoaId = p.id),
                        ),
                    ],
                  ),
                  if (categorias.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Categoria', style: titulo),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Todas'),
                          selected: _categoriaId == null,
                          onSelected: (_) => mudar(() => _categoriaId = null),
                        ),
                        for (final c in categorias)
                          ChoiceChip(
                            avatar: CircleAvatar(
                              radius: 6,
                              backgroundColor: corDe(c.cor),
                            ),
                            label: Text(c.nome),
                            selected: _categoriaId == c.id,
                            onSelected: (_) => mudar(() => _categoriaId = c.id),
                          ),
                      ],
                    ),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Todos os meses'),
                    subtitle: const Text('Ignora o mês escolhido no topo'),
                    value: _todosOsMeses,
                    onChanged: (valor) => mudar(() => _todosOsMeses = valor),
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _extras == 0
                              ? null
                              : () => mudar(() {
                                  _filtro = _filtrosRapidos.contains(_filtro)
                                      ? _filtro
                                      : FiltroDeContas.todas;
                                  _pessoaId = null;
                                  _categoriaId = null;
                                  _todosOsMeses = false;
                                }),
                          child: const Text('Limpar'),
                        ),
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.pop(contexto),
                          child: const Text('Pronto'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final boletos = ref.watch(boletosProvider);
    final cobrancas = ref.watch(cobrancasProvider);
    final compartilhadas = ref.watch(parcelasRecebidasProvider);
    final pessoa = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.id == _pessoaId)
        .firstOrNull;
    final categoria =
        (ref.watch(categoriasProvider).value ?? const <Categoria>[])
            .where((c) => c.id == _categoriaId)
            .firstOrNull;
    final itens = _calendario ? const <(DateTime, Widget)>[] : _itens();
    return Scaffold(
      appBar: Cabecalho(
        titulo: 'Movimentos',
        subtitulo: 'Tudo do mês num lugar só',
        acoes: [
          IconButton(
            tooltip: 'Buscar',
            // A busca é uma só no app inteiro: ela acha em tudo, não só
            // nesta lista.
            onPressed: () => abrirTela(context, const TelaBusca()),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: _calendario ? 'Lista' : 'Calendário',
            onPressed: () => setState(() => _calendario = !_calendario),
            icon: Icon(
              _calendario ? Icons.view_list : Icons.calendar_view_month,
            ),
          ),
          const MenuDaConta(),
        ],
      ),
      body: _calendario
          ? const CalendarioDoMes()
          : Column(
              children: [
                if (!_todosOsMeses) const SeletorDeMes(),
                SizedBox(
                  height: 52,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      spacing: 8,
                      children: [
                        FilterChip(
                          avatar: const Icon(Icons.tune, size: 18),
                          label: Text(
                            _extras == 0 ? 'Filtros' : 'Filtros ($_extras)',
                          ),
                          selected: _extras > 0,
                          onSelected: (_) => _abrirFiltros(),
                        ),
                        for (final filtro in _filtrosRapidos)
                          ChoiceChip(
                            label: Text(filtro.rotulo),
                            selected: _filtro == filtro,
                            onSelected: (_) => setState(() => _filtro = filtro),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_extras > 0)
                  SizedBox(
                    height: 44,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        spacing: 8,
                        children: [
                          if (!_filtrosRapidos.contains(_filtro))
                            InputChip(
                              label: Text(_filtro.rotulo),
                              onDeleted: () => setState(
                                () => _filtro = FiltroDeContas.todas,
                              ),
                            ),
                          if (pessoa != null)
                            InputChip(
                              avatar: const Icon(Icons.person, size: 18),
                              label: Text(pessoa.ehEu ? 'Eu' : pessoa.nome),
                              onDeleted: () => setState(() => _pessoaId = null),
                            ),
                          if (categoria != null)
                            InputChip(
                              avatar: const Icon(Icons.label, size: 18),
                              label: Text(categoria.nome),
                              onDeleted: () =>
                                  setState(() => _categoriaId = null),
                            ),
                          if (_todosOsMeses)
                            InputChip(
                              label: const Text('Todos os meses'),
                              onDeleted: () =>
                                  setState(() => _todosOsMeses = false),
                            ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: Carregado(
                    valor: _filtro == FiltroDeContas.deOutrasPessoas
                        ? compartilhadas
                        : boletos.isLoading
                        ? boletos
                        : cobrancas,
                    construir: (_) => itens.isEmpty
                        ? Vazio(_filtro.vazio)
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 4, bottom: 96),
                            itemCount: itens.length,
                            itemBuilder: (_, i) => itens[i].$2,
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ItemEntrada extends ConsumerWidget {
  const _ItemEntrada(this.entrada);

  final Entrada entrada;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recebida = entrada.recebidoEm != null;
    void alternar() => ref
        .read(repositorioProvider)
        .marcarEntradaRecebida(
          entrada.id,
          recebida ? null : ref.read(hojeProvider),
        );
    return CartaoDeLancamento(
      vencimento: entrada.data,
      hoje: ref.watch(hojeProvider),
      quitado: recebida,
      icone: Icons.south_west,
      titulo: entrada.descricao,
      valor: mostrarCentavos(entrada.valor),
      riscarValor: false,
      detalhes: [
        entrada.tipo.rotulo,
        if (entrada.repetir || entrada.serieId != null) 'todo mês',
      ].join(' · '),
      aoTocar: () => abrirTela(context, FormularioEntrada(entrada: entrada)),
      aoDeslizar: alternar,
      rotuloDoDeslize: 'Recebida',
      acoes: [
        if (recebida)
          IconButton(
            tooltip: 'Desmarcar recebimento',
            onPressed: alternar,
            icon: const Icon(Icons.check_circle),
          )
        else
          Tooltip(
            message: 'Marcar como recebida',
            child: FilledButton(
              onPressed: alternar,
              child: const Text('Recebida'),
            ),
          ),
      ],
    );
  }
}

class _ItemTransferencia extends ConsumerWidget {
  const _ItemTransferencia(this.item, {super.key});

  final TransferenciaDeConta item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contas = ref.watch(contasBancariasProvider).value ?? const [];
    String nome(int? id) =>
        contas.where((c) => c.id == id).firstOrNull?.nome ?? 'conta apagada';
    return CartaoDeLancamento(
      vencimento: item.data,
      hoje: ref.watch(hojeProvider),
      // Transferência não tem o que quitar: já aconteceu.
      quitado: true,
      riscarValor: false,
      icone: Icons.swap_horiz,
      titulo: item.observacao ?? 'Transferência',
      valor: mostrarCentavos(item.valor),
      detalhes: '${nome(item.deContaId)} → ${nome(item.paraContaId)}',
      acoes: const [],
      aoTocar: () =>
          abrirTela(context, FormularioTransferencia(transferencia: item)),
    );
  }
}

class _Fatura extends ConsumerWidget {
  const _Fatura(this.item);

  final BoletoDetalhado item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boleto = item.boleto;
    final cartao = (ref.watch(cartoesProvider).value ?? const [])
        .where((c) => c.id == boleto.cartaoId)
        .firstOrNull;
    final compras = [
      for (final p
          in ref.watch(parcelasProvider).value ?? const <ParcelaDaCompra>[])
        if (p.compra.cartaoId == boleto.cartaoId &&
            p.parcela.competencia == boleto.competencia)
          p,
    ];
    final valor = boleto.valorCentavos;
    final soma = compras.fold<int>(
      0,
      (total, item) => total + item.parcela.valor,
    );
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.credit_card, color: corDe(cartao?.cor)),
        title: Text(boleto.descricao),
        subtitle: Text(
          [
            valor == null ? 'Sem valor' : mostrarCentavos(valor),
            'vence ${formatarData(boleto.vencimento)}',
            // Paga com outro valor (juros do rotativo, pagamento parcial):
            // mostra o que saiu, como o item de boleto e Finanças.
            if (boleto.pagoEm != null)
              boleto.valorPago == null
                  ? 'paga'
                  : 'paga ${mostrarCentavos(boleto.valorPago!)}',
            '${compras.length} compra(s)',
          ].join(' · '),
        ),
        children: [
          for (final p in compras)
            ListTile(
              dense: true,
              title: Text(p.compra.descricao),
              subtitle: p.compra.qtdParcelas > 1
                  ? Text(
                      'Parcela ${p.parcela.numero} de ${p.compra.qtdParcelas}',
                    )
                  : null,
              trailing: Text(mostrarCentavos(p.parcela.valor)),
              onTap: () => abrirAcoesDaCompra(context, ref, p.compra),
            ),
          if (boleto.valorDigitado && valor != null && valor != soma)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Você digitou ${mostrarCentavos(valor)} e as compras '
                'lançadas somam ${mostrarCentavos(soma)}.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      abrirTela(context, FormularioBoleto(item: item)),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Abrir fatura'),
                ),
                if (cartao != null)
                  OutlinedButton.icon(
                    onPressed: () => abrirTela(
                      context,
                      FormularioCompra(cartaoId: cartao.id),
                    ),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Lançar compra'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCompartilhada extends ConsumerWidget {
  const _ItemCompartilhada(this.item, {super.key});

  final ParcelaCompartilhada item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitulo = [
      'De ${item.credorNome}',
      if (item.quitada) 'Quitada',
      if (!item.quitada && item.recebido > 0)
        'pago ${mostrarCentavos(item.recebido)} '
            'de ${mostrarCentavos(item.valor)}',
    ].join(' · ');

    Future<void> avisar() async {
      final mensageiro = ScaffoldMessenger.of(context);
      final canal = ref.read(canalCompartilhadoProvider);
      final quando = item.avisada ? null : ref.read(hojeProvider);
      await canal.avisarPagamento(item, quando);
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            quando == null
                ? 'Aviso desfeito'
                : '${item.credorNome} vai ver que você pagou',
          ),
        ),
      );
    }

    Future<void> copiarPix() async {
      final mensageiro = ScaffoldMessenger.of(context);
      await Clipboard.setData(ClipboardData(text: item.credorPix!));
      mensageiro.showSnackBar(
        SnackBar(content: Text('Chave Pix de ${item.credorNome} copiada')),
      );
    }

    return CartaoDeLancamento(
      vencimento: item.vencimento,
      hoje: ref.watch(hojeProvider),
      quitado: item.quitada,
      icone: Icons.receipt_long,
      titulo: item.titulo,
      valor: mostrarCentavos(item.quitada ? item.valor : item.saldo),
      detalhes: subtitulo,
      situacao: item.avisada ? 'Você avisou que pagou' : null,
      // Quem dá baixa é quem cobrou: aqui só dá para avisar que pagou.
      aoTocar: item.quitada ? null : avisar,
      acoes: [
        if (!item.quitada) ...[
          if (item.credorPix != null)
            IconButton(
              tooltip: 'Copiar Pix de ${item.credorNome}',
              onPressed: copiarPix,
              icon: const Icon(Icons.pix),
            ),
          item.avisada
              ? OutlinedButton(
                  onPressed: avisar,
                  child: const Text('Desfazer aviso'),
                )
              : Tooltip(
                  message: 'Avisar ${item.credorNome} que você pagou',
                  child: FilledButton(
                    onPressed: avisar,
                    child: const Text('Já paguei'),
                  ),
                ),
        ],
      ],
    );
  }
}
