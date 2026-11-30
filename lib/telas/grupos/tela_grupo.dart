import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/modelos.dart';
import '../../dominio/rateio.dart';
import '../cobrancas/envio_cobranca.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import 'formulario_gasto.dart';
import 'formulario_grupo.dart';

class TelaGrupo extends ConsumerWidget {
  const TelaGrupo({super.key, required this.grupoId});

  final int grupoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grupo = ref
        .watch(gruposProvider)
        .value
        ?.where((g) => g.id == grupoId)
        .firstOrNull;
    final membros = [
      for (final m
          in ref.watch(membrosProvider).value ?? const <MembroDoGrupo>[])
        if (m.grupoId == grupoId)
          Cota(pessoaId: m.pessoaId, pessoas: m.cotas),
    ];
    final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
    final cobrancas =
        (ref.watch(cobrancasProvider).value ?? const <CobrancaDetalhada>[])
            .where((c) => c.compra.grupoId == grupoId)
            .toList();
    final gastos =
        (ref.watch(parcelasProvider).value ?? const <ParcelaDaCompra>[])
            .where((p) => p.compra.grupoId == grupoId)
            .toList();
    final total = gastos.fold(0, (s, p) => s + p.parcela.valor);
    final aReceber = cobrancas.fold(0, (s, c) => s + c.saldo);
    final textos = Theme.of(context).textTheme;

    if (grupo == null) {
      return Scaffold(appBar: AppBar());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(grupo.nome),
        actions: [
          IconButton(
            tooltip: 'Editar grupo',
            onPressed: () => abrirTela(
              context,
              FormularioGrupo(grupo: grupo, membros: membros),
            ),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(
          context,
          FormularioGasto(grupoId: grupoId, membros: membros),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Gasto'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Total gasto'),
                    trailing: Text(
                      formatarCentavos(total),
                      style: textos.titleLarge,
                    ),
                  ),
                  ListTile(
                    title: const Text('Falta receber'),
                    trailing: Text(
                      formatarCentavos(aReceber),
                      style: textos.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            for (final membro in membros)
              if (pessoas
                      .where((p) => p.id == membro.pessoaId && !p.ehEu)
                      .firstOrNull
                  case final pessoa?)
                _Pessoa(
                  pessoa: pessoa,
                  cotas: membro.pessoas,
                  grupo: grupo,
                  cobrancas: cobrancas
                      .where((c) => c.pessoa.id == pessoa.id)
                      .toList(),
                ),
            if (cobrancas.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text('Cobranças do grupo', style: textos.titleLarge),
              ),
              for (final item in cobrancas)
                ItemCobranca(item, key: ValueKey(item.cobranca.id)),
            ] else
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Nenhum gasto ainda. Criado em ${formatarData(grupo.criadoEm)}.',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pessoa extends StatelessWidget {
  const _Pessoa({
    required this.pessoa,
    required this.cotas,
    required this.grupo,
    required this.cobrancas,
  });

  final Pessoa pessoa;
  final int cotas;
  final Grupo grupo;
  final List<CobrancaDetalhada> cobrancas;

  @override
  Widget build(BuildContext context) {
    final saldo = cobrancas.fold(0, (s, c) => s + c.saldo);
    final recebido = cobrancas.fold(0, (s, c) => s + c.recebido);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(
          cotas > 1 ? '${pessoa.nome} · por $cotas pessoas' : pessoa.nome,
        ),
        subtitle: Text(
          'Falta ${formatarCentavos(saldo)} · pagou ${formatarCentavos(recebido)}',
        ),
        trailing: saldo == 0
            ? null
            : IconButton(
                tooltip: 'Cobrar ${pessoa.nome}',
                icon: const Icon(Icons.send),
                onPressed: () => abrirEnvioDoGrupo(context, pessoa, grupo),
              ),
      ),
    );
  }
}
