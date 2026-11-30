import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../comum/componentes.dart';
import 'formulario_boleto.dart';
import 'item_boleto.dart';

class TelaBoletos extends ConsumerStatefulWidget {
  const TelaBoletos({super.key});

  @override
  ConsumerState<TelaBoletos> createState() => _TelaBoletosState();
}

class _TelaBoletosState extends ConsumerState<TelaBoletos> {
  bool _pagos = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Boletos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioBoleto()),
        icon: const Icon(Icons.add),
        label: const Text('Boleto'),
      ),
      body: Column(
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Em aberto')),
              ButtonSegment(value: true, label: Text('Pagos')),
            ],
            selected: {_pagos},
            onSelectionChanged: (escolha) =>
                setState(() => _pagos = escolha.first),
          ),
          Expanded(
            child: Carregado(
              valor: ref.watch(boletosProvider),
              construir: (todos) {
                final filtrados = todos
                    .where((i) => (i.boleto.pagoEm != null) == _pagos)
                    .toList();
                final itens = _pagos ? filtrados.reversed.toList() : filtrados;
                if (itens.isEmpty) {
                  return Vazio(
                    _pagos ? 'Nenhum boleto pago.' : 'Nenhum boleto em aberto.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: itens.length,
                  itemBuilder: (_, i) =>
                      ItemBoleto(itens[i], key: ValueKey(itens[i].boleto.id)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
