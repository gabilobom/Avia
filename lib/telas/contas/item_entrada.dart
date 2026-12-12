import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../comum/componentes.dart';
import '../comum/valores.dart';
import '../financas/formulario_entrada.dart';

/// Uma entrada numa lista, do mesmo jeito em Movimentos e nos detalhes do
/// "A receber": deslizar para a direita dá baixa, para a esquerda abre.
class ItemEntrada extends ConsumerWidget {
  const ItemEntrada(this.entrada, {super.key});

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
