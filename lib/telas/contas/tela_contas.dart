import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../boletos/item_boleto.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import 'nova_conta.dart';

enum FiltroDeContas {
  todas('Todas', 'Nenhuma conta em aberto.'),
  boletos('Boletos', 'Nenhum boleto em aberto.'),
  cobrancas('Cobranças', 'Nada a receber.'),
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

  List<(DateTime, Widget)> _itens() {
    final pagas = _filtro == FiltroDeContas.pagas;
    final boletos = ref.watch(boletosProvider).value ?? const [];
    final cobrancas = ref.watch(cobrancasProvider).value ?? const [];
    final itens = [
      if (_filtro != FiltroDeContas.cobrancas)
        for (final item in boletos)
          if ((item.boleto.pagoEm != null) == pagas)
            (
              item.boleto.vencimento,
              ItemBoleto(item, key: ValueKey('boleto ${item.boleto.id}')),
            ),
      if (_filtro != FiltroDeContas.boletos)
        for (final item in cobrancas)
          if ((item.saldo == 0) == pagas)
            (
              item.cobranca.vencimento,
              ItemCobranca(item, key: ValueKey('cobranca ${item.cobranca.id}')),
            ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return pagas ? itens.reversed.toList() : itens;
  }

  @override
  Widget build(BuildContext context) {
    final boletos = ref.watch(boletosProvider);
    final cobrancas = ref.watch(cobrancasProvider);
    final itens = _itens();
    return Scaffold(
      appBar: const Cabecalho(
        titulo: 'Contas',
        subtitulo: 'Boletos e cobranças por vencimento',
      ),
      floatingActionButton: const BotaoNovaConta(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final filtro in FiltroDeContas.values)
                    ChoiceChip(
                      label: Text(filtro.rotulo),
                      selected: _filtro == filtro,
                      onSelected: (_) => setState(() => _filtro = filtro),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Carregado(
              valor: boletos.isLoading ? boletos : cobrancas,
              construir: (_) => boletos.hasError
                  ? Vazio('Não foi possível carregar.\n${boletos.error}')
                  : itens.isEmpty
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
