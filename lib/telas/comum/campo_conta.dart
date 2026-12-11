import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/contas.dart';
import '../../dominio/bancos.dart';
import 'cores.dart';

/// Conta provável de um recebimento: a que foi usada no gasto, quando ainda
/// existe, depois a que foi marcada como principal, ou a única conta minha.
/// Com mais de uma conta e nenhuma principal não há palpite honesto, e aí o
/// recebimento fica sem conta até alguém informar.
int? contaProvavel(List<ContaBancaria> contas, {int? preferida}) {
  final minhas = [
    for (final conta in contas)
      if (conta.pessoaId == null) conta,
  ];
  if (preferida != null && minhas.any((c) => c.id == preferida)) {
    return preferida;
  }
  return contaPadrao(minhas);
}

/// Escolhe de qual conta o dinheiro sai (ou em qual cai). Só aparece quando há
/// conta minha cadastrada: conta de outra pessoa não movimenta o meu saldo.
class CampoConta extends ConsumerWidget {
  const CampoConta({
    super.key,
    required this.id,
    required this.aoMudar,
    this.rotulo = 'Saiu de qual conta',
    this.ajuda,
    this.vazio = 'Não informado',
  });

  final int? id;
  final ValueChanged<int?> aoMudar;
  final String rotulo;
  final String? ajuda;
  final String vazio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contas = [
      for (final conta
          in ref.watch(contasBancariasProvider).value ??
              const <ContaBancaria>[])
        if (conta.pessoaId == null) conta,
    ];
    if (contas.isEmpty) return const SizedBox.shrink();
    final atual = contas.any((c) => c.id == id) ? id : null;
    return DropdownButtonFormField<int?>(
      key: ValueKey((contas.length, atual)),
      initialValue: atual,
      isExpanded: true,
      decoration: InputDecoration(labelText: rotulo, helperText: ajuda),
      items: [
        DropdownMenuItem(value: null, child: Text(vazio)),
        for (final conta in contas)
          DropdownMenuItem(
            value: conta.id,
            child: Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.account_balance,
                  color:
                      corDe(conta.cor) ?? Color(tipoDeBanco(conta.banco).cor),
                ),
                Flexible(
                  child: Text(conta.nome, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
      ],
      onChanged: aoMudar,
    );
  }
}
