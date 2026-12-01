import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dominio/codigo.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';

bool podePagarAgora(BoletoDetalhado item) =>
    item.boleto.pagoEm == null &&
    item.paraPagar != null &&
    (item.responsavel == null || item.responsavel!.ehEu);

Future<void> pagarAgora(
  BuildContext context,
  WidgetRef ref,
  BoletoDetalhado item,
) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final repositorio = ref.read(repositorioProvider);
  final hoje = ref.read(hojeProvider);
  final pix = item.ehPix;
  await Clipboard.setData(
    ClipboardData(
      text: pix ? item.boleto.chavePix! : apenasDigitos(item.codigo!),
    ),
  );
  if (!context.mounted) return;
  final valor = item.boleto.valorCentavos;
  final pagou = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      icon: const Icon(Icons.content_paste),
      title: Text(pix ? 'Pix copiado' : 'Código copiado'),
      content: Text(
        [
          item.boleto.descricao,
          if (valor != null) formatarCentavos(valor),
          '',
          pix
              ? 'Abra o app do banco, escolha Pix e cole.'
              : 'Abra o app do banco, escolha pagar boleto e cole.',
          'Depois volte aqui para marcar como pago.',
        ].join('\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: const Text('Ainda não'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: const Text('Já paguei'),
        ),
      ],
    ),
  );
  if (pagou != true) return;
  await repositorio.definirPagamento(item.boleto.id, hoje);
  avisarComDesfazer(
    mensageiro,
    '${item.boleto.descricao} marcado como pago',
    () => repositorio.definirPagamento(item.boleto.id, null),
  );
}
