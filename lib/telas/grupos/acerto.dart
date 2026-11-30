import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/acerto.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';

class SecaoDeAcerto extends ConsumerWidget {
  const SecaoDeAcerto({
    super.key,
    required this.grupo,
    required this.gastos,
    required this.cobrancas,
  });

  final GrupoComMembros grupo;
  final List<Compra> gastos;
  final List<CobrancaDetalhada> cobrancas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
    final eu = pessoas.where((p) => p.ehEu).firstOrNull;
    final pagamentos =
        (ref.watch(pagamentosDeGrupoProvider).value ??
                const <PagamentoComPartes>[])
            .where((p) => p.pagamento.grupoId == grupo.grupo.id)
            .toList();
    if (eu == null) return const SizedBox.shrink();
    final textos = Theme.of(context).textTheme;
    String nome(int id) =>
        pessoas.where((p) => p.id == id).firstOrNull?.nome ?? '?';
    final transferencias = acertar(
      saldosDoGrupo([
        for (final gasto in gastos)
          Lancamento(
            pagador: eu.id,
            partes: {
              for (final c in cobrancas)
                if (c.compra.id == gasto.id) c.pessoa.id: c.cobranca.valor,
            },
          ),
        for (final c in cobrancas)
          if (c.recebido > 0)
            Lancamento(pagador: c.pessoa.id, partes: {eu.id: c.recebido}),
        for (final p in pagamentos)
          Lancamento(pagador: p.pagamento.pagadorId, partes: p.partes),
      ]),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pagamentos.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text('Pagos por outras pessoas', style: textos.titleLarge),
          ),
          for (final p in pagamentos)
            ListTile(
              title: Text(p.pagamento.descricao),
              subtitle: Text(
                '${nome(p.pagamento.pagadorId)} pagou '
                '${formatarCentavos(p.pagamento.valor)} · '
                '${formatarData(p.pagamento.data)}',
              ),
              trailing: IconButton(
                tooltip: 'Excluir pagamento',
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  final repositorio = ref.read(repositorioProvider);
                  if (await confirmarExclusao(
                    context,
                    'O pagamento sai do acerto.',
                  )) {
                    await repositorio.excluirPagamentoDeGrupo(p.pagamento.id);
                  }
                },
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text('Acerto de contas', style: textos.titleLarge),
        ),
        if (transferencias.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Tudo acertado.'),
          )
        else ...[
          for (final t in transferencias)
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text(
                '${t.de == eu.id ? 'Você' : nome(t.de)} paga '
                '${formatarCentavos(t.valor)} para '
                '${t.para == eu.id ? 'você' : nome(t.para)}',
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Já desconta o que foi recebido. As cobranças continuam com o '
              'valor cheio; registre o que for acertado.',
            ),
          ),
        ],
      ],
    );
  }
}
