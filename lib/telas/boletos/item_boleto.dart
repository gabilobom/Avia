import '../comum/valores.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/situacao.dart';
import '../../servicos/parcelas_compartilhadas.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/selecao.dart';
import 'envio_boleto.dart';
import 'formulario_boleto.dart';
import 'pagar_agora.dart';

class ItemBoleto extends ConsumerWidget {
  const ItemBoleto(this.item, {super.key});

  final BoletoDetalhado item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boleto = item.boleto;
    final paga = boleto.pagoEm != null;
    // Paga com multa, juros ou desconto, vale o que saiu: é o número que
    // Finanças e o saldo da conta usam.
    final valor = boleto.valorPago ?? boleto.valorCentavos;
    // O vencimento já aparece no quadrado de data do cartão: repeti-lo aqui
    // só rouba espaço do que é só desta conta.
    final detalhes = [
      if (boleto.valorPago != null && boleto.valorCentavos != null)
        'conta de ${mostrarCentavos(boleto.valorCentavos!)}',
      ?item.responsavel?.nome,
      if (boleto.mesDoOrcamento case final mes?)
        'no orçamento de ${nomeDoMes(DateTime.parse('$mes-01'))}',
    ].join(' · ');

    Future<void> alternarPagamento() async {
      final repositorio = ref.read(repositorioProvider);
      final mensageiro = ScaffoldMessenger.of(context);
      if (paga) {
        await repositorio.definirPagamento(boleto.id, null);
      } else if (!await marcarComoPago(context, ref, boleto)) {
        return;
      }
      avisarComDesfazer(
        mensageiro,
        paga ? 'Voltou para pendente' : 'Marcado como pago',
        // Restaura o boleto como estava: pago com multa volta com a multa.
        () => repositorio.restaurarPagamento(boleto),
      );
    }

    Future<void> copiarPix() async {
      final mensageiro = ScaffoldMessenger.of(context);
      await Clipboard.setData(ClipboardData(text: boleto.chavePix!));
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Pix copiado. Cole no app do banco.')),
      );
    }

    final cor = boleto.cartaoId != null
        ? (ref.watch(cartoesProvider).value ?? const [])
              .where((c) => c.id == boleto.cartaoId)
              .firstOrNull
              ?.cor
        : (ref.watch(categoriasProvider).value ?? const [])
              .where((c) => c.id == boleto.categoriaId)
              .firstOrNull
              ?.cor;

    // Quem paga avisou pelo app dele. A baixa continua comigo.
    final avisada =
        !paga &&
        (ref.watch(parcelasAvisadasProvider).value ?? const []).any(
          (p) => p.id == idDaConta(p.credorId, boleto.id),
        );

    final selecao = Selecao.de(context);
    final selecionando = selecao?.ativa ?? false;
    void marcar() => selecao!.alternarBoleto(boleto.id);

    return CartaoDeLancamento(
      aoSegurar: selecao == null ? null : marcar,
      selecionando: selecionando,
      selecionado: selecao?.boletos.contains(boleto.id) ?? false,
      vencimento: boleto.vencimento,
      cor: corDe(cor),
      aoDeslizar: alternarPagamento,
      hoje: ref.watch(hojeProvider),
      quitado: paga,
      titulo: boleto.descricao,
      valor: valor == null ? 'Sem valor' : mostrarCentavos(valor),
      detalhes: detalhes,
      situacao: avisada ? 'Avisou que pagou' : etiquetaDoBoleto(item),
      aoTocar: selecionando
          ? marcar
          : () => abrirTela(context, FormularioBoleto(item: item)),
      acoes: [
        if (podePagarAgora(item))
          IconButton(
            tooltip: 'Pagar agora',
            onPressed: () => pagarAgora(context, ref, item),
            icon: Icon(item.ehPix ? Icons.pix : Icons.payments),
          )
        else if (!paga && item.ehPix)
          IconButton(
            tooltip: 'Copiar Pix',
            onPressed: copiarPix,
            icon: const Icon(Icons.pix),
          ),
        if (!paga && item.paraPagar != null)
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
