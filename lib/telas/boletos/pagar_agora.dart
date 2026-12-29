import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/codigo.dart';
import '../../dominio/contas.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';

bool podePagarAgora(BoletoDetalhado item) =>
    item.boleto.pagoEm == null &&
    item.paraPagar != null &&
    (item.responsavel == null || item.responsavel!.ehEu);

/// Marca como pago hoje. Conta minha de um mês que ainda não começou pergunta
/// de qual mês sai o dinheiro: sem isso o orçamento de dezembro ignoraria a
/// conta de janeiro paga antes da hora. Falso quando a pessoa desiste.
Future<bool> marcarComoPago(
  BuildContext context,
  WidgetRef ref,
  Boleto boleto,
) async {
  final repositorio = ref.read(repositorioProvider);
  final hoje = ref.read(hojeProvider);
  final daConta = orcamentoDoBoleto(boleto);
  final deHoje = competenciaDe(hoje);
  String? orcamento;
  if (boleto.quemArca == QuemArca.eu && daConta.compareTo(deHoje) > 0) {
    final mesDaConta = nomeDoMes(DateTime.parse('$daConta-01'));
    final mesDeHoje = nomeDoMes(hoje);
    orcamento = await showDialog<String>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('De qual mês sai o dinheiro?'),
        content: Text(
          '${boleto.descricao} é de $mesDaConta e você está pagando em '
          '$mesDeHoje. Escolha o mês em que ela entra no orçamento e na '
          'sobra.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, daConta),
            child: Text('De $mesDaConta'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, deHoje),
            child: Text('De $mesDeHoje'),
          ),
        ],
      ),
    );
    if (orcamento == null) return false;
  }
  await repositorio.definirPagamento(
    boleto.id,
    hoje,
    mesDoOrcamento: orcamento == daConta ? null : orcamento,
  );
  return true;
}

Future<void> pagarAgora(
  BuildContext context,
  WidgetRef ref,
  BoletoDetalhado item,
) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final repositorio = ref.read(repositorioProvider);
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
  if (pagou != true || !context.mounted) return;
  if (!await marcarComoPago(context, ref, item.boleto)) return;
  avisarComDesfazer(
    mensageiro,
    '${item.boleto.descricao} marcado como pago',
    () => repositorio.definirPagamento(item.boleto.id, null),
  );
}
