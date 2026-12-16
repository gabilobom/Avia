import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dominio/modelos.dart';
import '../../dominio/situacao.dart';
import '../comum/campo_conta.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/selecao.dart';
import 'envio_cobranca.dart';
import 'formulario_cobranca.dart';

class ItemCobranca extends ConsumerWidget {
  const ItemCobranca(this.item, {super.key});

  final CobrancaDetalhada item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cobranca = item.cobranca;
    final recebida = item.saldo == 0;
    Future<void> alternarRecebimento() async {
      final repositorio = ref.read(repositorioProvider);
      final hoje = ref.read(hojeProvider);
      final mensageiro = ScaffoldMessenger.of(context);
      if (recebida) {
        final confirmou = await showDialog<bool>(
          context: context,
          builder: (dialogo) => AlertDialog(
            title: const Text('Desfazer recebimento?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogo, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogo, true),
                child: const Text('Desfazer'),
              ),
            ],
          ),
        );
        if (confirmou ?? false) {
          await repositorio.desfazerRecebimentos(cobranca.id);
        }
        return;
      }
      await repositorio.receberSaldo(
        cobranca.id,
        hoje,
        contaId: contaProvavel(
          ref.read(contasBancariasProvider).value ?? const [],
          preferida: item.compra.contaId,
        ),
      );
      avisarComDesfazer(
        mensageiro,
        'Marcado como recebido',
        () => repositorio.desfazerRecebimentos(cobranca.id),
      );
    }

    // A pessoa pode avisar pelo app dela que pagou. O recebimento continua
    // sendo meu, mas o aviso aparece aqui para eu conferir.
    final avisada =
        !recebida &&
        (ref.watch(parcelasAvisadasProvider).value ?? const []).any(
          (p) => p.id.endsWith('_${cobranca.id}'),
        );

    final cor = (ref.watch(categoriasProvider).value ?? const [])
        .where((c) => c.id == item.compra.categoriaId)
        .firstOrNull
        ?.cor;

    final selecao = Selecao.de(context);
    final selecionando = selecao?.ativa ?? false;
    void marcar() => selecao!.alternarCobranca(cobranca.id);

    return CartaoDeLancamento(
      aoSegurar: selecao == null ? null : marcar,
      selecionando: selecionando,
      selecionado: selecao?.cobrancas.contains(cobranca.id) ?? false,
      vencimento: cobranca.vencimento,
      cor: corDe(cor),
      aoDeslizar: alternarRecebimento,
      rotuloDoDeslize: 'Recebido',
      hoje: ref.watch(hojeProvider),
      quitado: recebida,
      titulo: item.titulo,
      valor: mostrarCentavos(recebida ? cobranca.valor : item.saldo),
      detalhes: [
        item.pessoa.nome,
        if (!recebida && item.recebido > 0)
          'já recebi ${mostrarCentavos(item.recebido)} '
              'de ${mostrarCentavos(cobranca.valor)}',
      ].join(' · '),
      situacao: avisada ? 'Avisou que pagou' : etiquetaDaCobranca(item),
      aoTocar: selecionando
          ? marcar
          : () => abrirTela(context, FormularioCobranca(item: item)),
      acoes: [
        if (!recebida)
          IconButton(
            tooltip: 'Cobrar no WhatsApp',
            onPressed: () => abrirEnvioDeCobranca(context, item),
            icon: const Icon(Icons.send),
          ),
        if (recebida)
          IconButton(
            tooltip: 'Desfazer recebimento',
            onPressed: alternarRecebimento,
            icon: const Icon(Icons.check_circle),
          )
        else
          Tooltip(
            message: 'Marcar como recebido',
            child: FilledButton(
              onPressed: alternarRecebimento,
              child: const Text('Recebido'),
            ),
          ),
      ],
    );
  }
}
