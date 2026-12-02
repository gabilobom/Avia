import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/busca.dart';
import '../../dominio/modelos.dart';
import '../../dominio/periodo.dart';
import '../boletos/formulario_boleto.dart';
import '../boletos/item_boleto.dart';
import '../calendario/tela_calendario.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/menu_da_conta.dart';
import '../comum/seletor_de_mes.dart';
import '../financas/formulario_entrada.dart';

enum FiltroDeContas {
  todas('Tudo', 'Nada em aberto neste mês.'),
  aPagar('A pagar', 'Nada para pagar.'),
  aReceber('A receber', 'Nada a receber.'),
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
  bool _buscando = false;
  bool _calendario = false;
  String _termo = '';
  int? _pessoaId;
  int? _categoriaId;

  bool get _procurando => _termo.trim().isNotEmpty;

  bool _visivel(DateTime data, bool quitado) =>
      _todosOsMeses ||
      _procurando ||
      noPeriodo(
        data,
        quitado: quitado,
        mes: ref.watch(mesProvider),
        hoje: ref.watch(hojeProvider),
      );

  bool _doBoleto(BoletoDetalhado item) =>
      (_pessoaId == null || item.boleto.responsavelId == _pessoaId) &&
      (_categoriaId == null || item.boleto.categoriaId == _categoriaId) &&
      combina(
        _termo,
        textos: [
          item.boleto.descricao,
          item.responsavel?.nome,
          item.codigo,
          item.boleto.chavePix,
        ],
        valor: item.boleto.valorCentavos,
      );

  bool _daCobranca(CobrancaDetalhada item) =>
      (_pessoaId == null || item.pessoa.id == _pessoaId) &&
      (_categoriaId == null || item.compra.categoriaId == _categoriaId) &&
      combina(
        _termo,
        textos: [item.titulo, item.pessoa.nome],
        valor: item.cobranca.valor,
      );

  List<(DateTime, Widget)> _itens() {
    final boletos = ref.watch(boletosProvider).value ?? const [];
    final cobrancas = ref.watch(cobrancasProvider).value ?? const [];
    final pagas = _filtro == FiltroDeContas.pagas;
    if (_filtro == FiltroDeContas.entradas) {
      return [
        for (final entrada in ref.watch(entradasProvider).value ?? const [])
          if (_visivel(entrada.data, true) &&
              _pessoaId == null &&
              _categoriaId == null &&
              combina(
                _termo,
                textos: [entrada.descricao, entrada.tipo.rotulo],
                valor: entrada.valor,
              ))
            (entrada.data, _ItemEntrada(entrada)),
      ]..sort((a, b) => b.$1.compareTo(a.$1));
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

  Future<void> _escolherPessoa() async {
    final pessoas = [
      for (final p in ref.read(pessoasProvider).value ?? const <Pessoa>[])
        if (p.ativo) p,
    ];
    final escolha = await showDialog<int>(
      context: context,
      builder: (dialogo) => SimpleDialog(
        title: const Text('Filtrar por pessoa'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogo, -1),
            child: const Text('Todas as pessoas'),
          ),
          for (final p in pessoas)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogo, p.id),
              child: Text(p.ehEu ? 'Eu' : p.nome),
            ),
        ],
      ),
    );
    if (escolha == null) return;
    setState(() => _pessoaId = escolha == -1 ? null : escolha);
  }

  Future<void> _escolherCategoria() async {
    final categorias =
        ref.read(categoriasProvider).value ?? const <Categoria>[];
    final escolha = await showDialog<int>(
      context: context,
      builder: (dialogo) => SimpleDialog(
        title: const Text('Filtrar por categoria'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogo, -1),
            child: const Text('Todas as categorias'),
          ),
          for (final c in categorias)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogo, c.id),
              child: Row(
                spacing: 8,
                children: [
                  CircleAvatar(radius: 8, backgroundColor: corDe(c.cor)),
                  Text(c.nome),
                ],
              ),
            ),
        ],
      ),
    );
    if (escolha == null) return;
    setState(() => _categoriaId = escolha == -1 ? null : escolha);
  }

  @override
  Widget build(BuildContext context) {
    final boletos = ref.watch(boletosProvider);
    final cobrancas = ref.watch(cobrancasProvider);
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
            onPressed: () => setState(() {
              _buscando = !_buscando;
              _calendario = false;
              if (!_buscando) _termo = '';
            }),
            icon: Icon(_buscando ? Icons.search_off : Icons.search),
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
                if (_buscando)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Nome, pessoa ou valor',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (texto) => setState(() => _termo = texto),
                    ),
                  ),
                if (!_todosOsMeses && !_procurando) const SeletorDeMes(),
                SizedBox(
                  height: 48,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        for (final filtro in FiltroDeContas.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(filtro.rotulo),
                              selected: _filtro == filtro,
                              onSelected: (_) =>
                                  setState(() => _filtro = filtro),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: const Icon(Icons.person, size: 18),
                            label: Text(
                              pessoa == null
                                  ? 'Pessoa'
                                  : pessoa.ehEu
                                  ? 'Eu'
                                  : pessoa.nome,
                            ),
                            selected: pessoa != null,
                            onSelected: (_) => _escolherPessoa(),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: const Icon(Icons.label, size: 18),
                            label: Text(categoria?.nome ?? 'Categoria'),
                            selected: categoria != null,
                            onSelected: (_) => _escolherCategoria(),
                          ),
                        ),
                        FilterChip(
                          label: const Text('Todos os meses'),
                          selected: _todosOsMeses,
                          onSelected: (valor) =>
                              setState(() => _todosOsMeses = valor),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Carregado(
                    valor: boletos.isLoading ? boletos : cobrancas,
                    construir: (_) => boletos.hasError
                        ? const Vazio('Não foi possível carregar.')
                        : itens.isEmpty
                        ? Vazio(
                            _procurando ? 'Nada encontrado.' : _filtro.vazio,
                          )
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
  Widget build(BuildContext context, WidgetRef ref) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: IconButton(
        tooltip: entrada.recebidoEm == null
            ? 'Marcar como recebida'
            : 'Desmarcar recebimento',
        onPressed: () => ref
            .read(repositorioProvider)
            .marcarEntradaRecebida(
              entrada.id,
              entrada.recebidoEm == null ? ref.read(hojeProvider) : null,
            ),
        icon: Icon(
          entrada.recebidoEm == null
              ? Icons.radio_button_unchecked
              : Icons.check_circle,
        ),
      ),
      title: Text(entrada.descricao),
      subtitle: Text(
        '${entrada.tipo.rotulo} · ${formatarData(entrada.data)}'
        '${entrada.recebidoEm == null ? '' : ' · recebida'}',
      ),
      trailing: Text(
        formatarCentavos(entrada.valor),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: () => abrirTela(context, FormularioEntrada(entrada: entrada)),
    ),
  );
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
      for (final p in ref.watch(parcelasProvider).value ?? const [])
        if (p.compra.cartaoId == boleto.cartaoId &&
            p.parcela.competencia == boleto.competencia)
          p,
    ];
    final valor = boleto.valorCentavos;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.credit_card, color: corDe(cartao?.cor)),
        title: Text(boleto.descricao),
        subtitle: Text(
          [
            valor == null ? 'Sem valor' : formatarCentavos(valor),
            'vence ${formatarData(boleto.vencimento)}',
            if (boleto.pagoEm != null) 'paga',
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
              trailing: Text(formatarCentavos(p.parcela.valor)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () =>
                    abrirTela(context, FormularioBoleto(item: item)),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Abrir fatura'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
