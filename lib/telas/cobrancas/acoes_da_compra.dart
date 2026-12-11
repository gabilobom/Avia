import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../comum/valores.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../comum/componentes.dart';
import '../comum/dialogo_de_valor.dart';

/// O que dá para fazer com uma compra a partir da fatura ou da tela do cartão.
/// Compra sem cobrança (toda sua) não tem outra porta de entrada: sem isto,
/// uma assinatura só sua somaria na fatura para sempre.
Future<void> abrirAcoesDaCompra(
  BuildContext context,
  WidgetRef ref,
  Compra compra,
) async {
  final repositorio = ref.read(repositorioProvider);
  final mensageiro = ScaffoldMessenger.of(context);
  final escolha = await showModalBottomSheet<_Acao>(
    context: context,
    showDragHandle: true,
    // Com quatro opções a folha passa de 9/16 da tela em aparelho baixo ou
    // deitado: rola em vez de estourar.
    isScrollControlled: true,
    builder: (folha) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                compra.descricao,
                style: Theme.of(folha).textTheme.titleLarge,
              ),
              subtitle: Text(
                [
                  'Compra de ${formatarData(compra.dataCompra)}',
                  if (compra.mensal)
                    '${mostrarCentavos(compra.valorTotal)} todo mês'
                  else if (compra.qtdParcelas > 1)
                    '${mostrarCentavos(compra.valorTotal)} em '
                        '${compra.qtdParcelas}x'
                  else
                    mostrarCentavos(compra.valorTotal),
                ].join(' · '),
              ),
            ),
            if (compra.cartaoId != null && compra.valorTotal > 0)
              ListTile(
                leading: const Icon(Icons.undo),
                title: const Text('Estornar ou devolver'),
                subtitle: const Text('Lança um crédito na fatura'),
                onTap: () => Navigator.pop(folha, _Acao.estornar),
              ),
            if (!compra.mensal && compra.qtdParcelas > 1)
              ListTile(
                leading: const Icon(Icons.fast_forward),
                title: const Text('Antecipar parcelas'),
                subtitle: const Text(
                  'Traz as que faltam para a fatura de agora',
                ),
                onTap: () => Navigator.pop(folha, _Acao.antecipar),
              ),
            if (compra.mensal)
              ListTile(
                leading: const Icon(Icons.event_busy),
                title: const Text('Parar de repetir todo mês'),
                subtitle: const Text(
                  'As faturas que já vieram ficam; as próximas não',
                ),
                onTap: () => Navigator.pop(folha, _Acao.parar),
              ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Excluir compra'),
              subtitle: const Text('Sai de todas as faturas'),
              onTap: () => Navigator.pop(folha, _Acao.excluir),
            ),
          ],
        ),
      ),
    ),
  );
  if (escolha == null || !context.mounted) return;
  final hoje = ref.read(hojeProvider);
  switch (escolha) {
    case _Acao.estornar:
      final resta =
          compra.valorTotal - await repositorio.valorJaEstornado(compra.id);
      if (!context.mounted) return;
      if (resta <= 0) {
        mensageiro.showSnackBar(
          const SnackBar(content: Text('Esta compra já foi estornada')),
        );
        return;
      }
      final informado = await pedirValorEConta(
        context,
        titulo: 'Quanto foi estornado?',
        rotuloDaConta: '',
        botao: 'Lançar crédito',
        comConta: false,
        valorInicial: resta,
      );
      if (informado == null) return;
      try {
        await repositorio.estornarCompra(
          compra,
          valor: informado.valor ?? 0,
          data: hoje,
        );
        await repositorio.gerarRecorrencias(hoje);
        mensageiro.showSnackBar(
          const SnackBar(content: Text('Crédito lançado na fatura')),
        );
      } on AlteracaoNaoPermitida catch (erro) {
        mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
      }
    case _Acao.antecipar:
      try {
        await repositorio.anteciparParcelas(compra, hoje);
        // As faturas guardam a soma das parcelas: recalcula na hora.
        await repositorio.gerarRecorrencias(hoje);
        mensageiro.showSnackBar(
          const SnackBar(content: Text('Parcelas trazidas para a fatura')),
        );
      } on AlteracaoNaoPermitida catch (erro) {
        mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
      }
    case _Acao.parar:
      await repositorio.pararCompraMensal(compra.id);
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Não entra mais nas próximas faturas')),
      );
    case _Acao.excluir:
      if (!await confirmarExclusao(
        context,
        'A compra, as parcelas e as cobranças dela serão apagadas, e a '
        'fatura é recalculada.',
      )) {
        return;
      }
      await repositorio.excluirCompra(compra.id);
      // A fatura aberta guarda a soma das compras: sem recalcular, ela
      // continuaria cobrando a compra que acabou de sair.
      await repositorio.gerarRecorrencias(hoje);
  }
}

enum _Acao { estornar, antecipar, parar, excluir }
