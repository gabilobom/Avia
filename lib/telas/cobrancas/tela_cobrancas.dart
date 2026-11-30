import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../comum/componentes.dart';
import 'formulario_cobranca.dart';
import 'item_cobranca.dart';

class TelaCobrancas extends ConsumerStatefulWidget {
  const TelaCobrancas({super.key});

  @override
  ConsumerState<TelaCobrancas> createState() => _TelaCobrancasState();
}

class _TelaCobrancasState extends ConsumerState<TelaCobrancas> {
  bool _recebidas = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cobranças')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioCobranca()),
        icon: const Icon(Icons.add),
        label: const Text('Cobrança'),
      ),
      body: Column(
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('A receber')),
              ButtonSegment(value: true, label: Text('Recebidas')),
            ],
            selected: {_recebidas},
            onSelectionChanged: (escolha) =>
                setState(() => _recebidas = escolha.first),
          ),
          Expanded(
            child: Carregado(
              valor: ref.watch(cobrancasProvider),
              construir: (todas) {
                final filtradas = todas
                    .where((i) => (i.saldo == 0) == _recebidas)
                    .toList();
                final itens = _recebidas
                    ? filtradas.reversed.toList()
                    : filtradas;
                if (itens.isEmpty) {
                  return Vazio(
                    _recebidas
                        ? 'Nenhuma cobrança recebida.'
                        : 'Nada a receber.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: itens.length,
                  itemBuilder: (_, i) => ItemCobranca(
                    itens[i],
                    key: ValueKey(itens[i].cobranca.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
