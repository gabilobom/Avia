import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../servicos/parcelas_compartilhadas.dart';
import '../comum/componentes.dart';
import '../comum/valores.dart';

/// Uma parcela ou conta que outra pessoa lançou para eu pagar.
class ItemCompartilhada extends ConsumerWidget {
  const ItemCompartilhada(this.item, {super.key});

  final ParcelaCompartilhada item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalhes = [
      'De ${item.credorNome}',
      if (item.dinheiroDoCredor) 'com o dinheiro de quem lançou',
      if (item.quitada) item.ehConta ? 'Paga' : 'Quitada',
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

    Future<void> copiar(String texto, String mensagem) async {
      final mensageiro = ScaffoldMessenger.of(context);
      await Clipboard.setData(ClipboardData(text: texto));
      mensageiro.showSnackBar(SnackBar(content: Text(mensagem)));
    }

    return CartaoDeLancamento(
      vencimento: item.vencimento,
      hoje: ref.watch(hojeProvider),
      quitado: item.quitada,
      icone: Icons.receipt_long,
      titulo: item.titulo,
      valor: item.semValor
          ? 'Sem valor'
          : mostrarCentavos(item.quitada ? item.valor : item.saldo),
      detalhes: detalhes,
      situacao: item.avisada ? 'Você avisou que pagou' : null,
      // Quem dá baixa é quem lançou: aqui só dá para avisar que pagou.
      acoes: [
        if (!item.quitada) ...[
          if (item.codigo case final codigo?)
            IconButton(
              tooltip: 'Copiar código',
              onPressed: () => copiar(codigo, 'Código copiado'),
              icon: const Icon(Icons.copy),
            )
          else if (item.pix case final pix?)
            IconButton(
              tooltip: 'Copiar Pix',
              onPressed: () =>
                  copiar(pix, 'Pix copiado. Cole no app do banco.'),
              icon: const Icon(Icons.pix),
            )
          else if (item.credorPix case final pix?)
            IconButton(
              tooltip: 'Copiar Pix de ${item.credorNome}',
              onPressed: () =>
                  copiar(pix, 'Chave Pix de ${item.credorNome} copiada'),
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
