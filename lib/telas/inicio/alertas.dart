import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/financas.dart';
import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../ajustes/tela_categorias.dart';
import '../cobrancas/envio_cobranca.dart';
import '../comum/componentes.dart';

const limiteDeAlerta = 0.8;

class AlertasDoPainel extends ConsumerWidget {
  const AlertasDoPainel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoje = ref.watch(hojeProvider);
    final dados = ref.watch(dadosFinanceirosProvider);
    final cobrancas = ref.watch(cobrancasProvider).value ?? const [];
    final estourando = dados == null
        ? const <UsoDoOrcamento>[]
        : usoDoOrcamento(
            dados,
            hoje,
          ).where((u) => u.proporcao >= limiteDeAlerta).toList();
    final atrasados = <int, (Pessoa, int)>{};
    for (final item in cobrancas) {
      if (item.saldo == 0 || !item.cobranca.vencimento.isBefore(hoje)) {
        continue;
      }
      final atual = atrasados[item.pessoa.id];
      atrasados[item.pessoa.id] = (item.pessoa, (atual?.$2 ?? 0) + item.saldo);
    }
    final cores = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final uso in estourando)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(
                Icons.warning_amber,
                color: uso.proporcao >= 1 ? cores.error : cores.tertiary,
              ),
              title: Text(
                uso.proporcao >= 1
                    ? 'Orçamento de ${uso.categoria} estourou'
                    : '${uso.categoria}: ${(uso.proporcao * 100).round()}% '
                          'do orçamento',
              ),
              subtitle: Text(
                '${formatarCentavos(uso.gasto)} de '
                '${formatarCentavos(uso.limite)}',
              ),
              onTap: () => abrirTela(context, const TelaCategorias()),
            ),
          ),
        if (atrasados.isNotEmpty)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text('Quem está te devendo com atraso'),
                ),
                for (final (pessoa, valor) in atrasados.values)
                  ListTile(
                    title: Text(pessoa.nome),
                    subtitle: Text(formatarCentavos(valor)),
                    trailing: FilledButton(
                      onPressed: () => abrirCobrancaDaPessoa(context, pessoa),
                      child: const Text('Cobrar'),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
