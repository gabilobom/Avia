import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dominio/modelos.dart';
import '../../dominio/situacao.dart';
import '../comum/componentes.dart';
import 'envio_boleto.dart';
import 'formulario_boleto.dart';

class ItemBoleto extends ConsumerWidget {
  const ItemBoleto(this.item, {super.key});

  final BoletoDetalhado item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boleto = item.boleto;
    final paga = boleto.pagoEm != null;
    final vencida =
        !paga && estaVencido(boleto.vencimento, ref.watch(hojeProvider));
    final valor = boleto.valorCentavos;
    final detalhes = [
      valor == null ? 'Sem valor' : formatarCentavos(valor),
      'vence ${formatarData(boleto.vencimento)}',
      ?item.responsavel?.nome,
    ].join(' · ');

    Future<void> alternarPagamento() async {
      final repositorio = ref.read(repositorioProvider);
      final mensageiro = ScaffoldMessenger.of(context);
      final anterior = boleto.pagoEm;
      final novo = paga ? null : ref.read(hojeProvider);
      await repositorio.definirPagamento(boleto.id, novo);
      avisarComDesfazer(
        mensageiro,
        paga ? 'Voltou para pendente' : 'Marcado como pago',
        () => repositorio.definirPagamento(boleto.id, anterior),
      );
    }

    return ListTile(
      leading: const Icon(Icons.receipt),
      title: Text(boleto.descricao),
      subtitle: Text.rich(
        TextSpan(
          text: '$detalhes\n',
          children: [
            TextSpan(
              text: vencida
                  ? 'Vencida · ${situacaoDoBoleto(item).rotulo}'
                  : situacaoDoBoleto(item).rotulo,
              style: vencida
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
            ),
          ],
        ),
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!paga && item.codigo != null)
            IconButton(
              tooltip: 'Enviar no WhatsApp',
              onPressed: () => abrirEnvioDeBoleto(context, item),
              icon: const Icon(Icons.send),
            ),
          IconButton(
            tooltip: paga ? 'Voltar para pendente' : 'Marcar como pago',
            onPressed: alternarPagamento,
            icon: Icon(paga ? Icons.check_circle : Icons.check_circle_outline),
          ),
        ],
      ),
      onTap: () => abrirTela(context, FormularioBoleto(item: item)),
    );
  }
}
