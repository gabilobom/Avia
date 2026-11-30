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

    return CartaoDeLancamento(
      vencimento: boleto.vencimento,
      hoje: ref.watch(hojeProvider),
      quitado: paga,
      titulo: boleto.descricao,
      detalhes: detalhes,
      situacao: situacaoDoBoleto(item).rotulo,
      aoTocar: () => abrirTela(context, FormularioBoleto(item: item)),
      acoes: [
        if (!paga && item.codigo != null)
          IconButton(
            tooltip: 'Enviar no WhatsApp',
            onPressed: () => abrirEnvioDeBoleto(context, item),
            icon: const Icon(Icons.send),
          ),
        if (paga)
          IconButton(
            tooltip: 'Voltar para pendente',
            onPressed: alternarPagamento,
            icon: const Icon(Icons.check_circle),
          )
        else
          Tooltip(
            message: 'Marcar como pago',
            child: FilledButton(
              onPressed: alternarPagamento,
              child: const Text('Pago'),
            ),
          ),
      ],
    );
  }
}
