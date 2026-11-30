import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dominio/modelos.dart';
import '../../dominio/situacao.dart';
import '../comum/componentes.dart';
import 'envio_cobranca.dart';
import 'formulario_cobranca.dart';

class ItemCobranca extends ConsumerWidget {
  const ItemCobranca(this.item, {super.key});

  final CobrancaDetalhada item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cobranca = item.cobranca;
    final recebida = item.saldo == 0;
    final vencida =
        !recebida && estaVencido(cobranca.vencimento, ref.watch(hojeProvider));
    final situacao = situacaoDaCobranca(item).rotulo;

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
      await repositorio.receberSaldo(cobranca.id, hoje);
      avisarComDesfazer(
        mensageiro,
        'Marcado como recebido',
        () => repositorio.desfazerRecebimentos(cobranca.id),
      );
    }

    return ListTile(
      leading: const Icon(Icons.pix),
      title: Text('${item.pessoa.nome} · ${item.titulo}'),
      subtitle: Text.rich(
        TextSpan(
          text:
              '${formatarCentavos(cobranca.valor)} · '
              'vence ${formatarData(cobranca.vencimento)}\n',
          children: [
            TextSpan(
              text: vencida ? 'Vencida · $situacao' : situacao,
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
          if (!recebida)
            IconButton(
              tooltip: 'Cobrar no WhatsApp',
              onPressed: () => abrirEnvioDeCobranca(context, item),
              icon: const Icon(Icons.send),
            ),
          IconButton(
            tooltip: recebida ? 'Desfazer recebimento' : 'Marcar como recebido',
            onPressed: alternarRecebimento,
            icon: Icon(
              recebida ? Icons.check_circle : Icons.check_circle_outline,
            ),
          ),
        ],
      ),
      onTap: () => abrirTela(context, FormularioCobranca(item: item)),
    );
  }
}
