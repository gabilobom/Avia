import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/modelos.dart';
import '../cobrancas/envio_cobranca.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import 'acerto.dart';
import 'formulario_gasto.dart';
import 'formulario_grupo.dart';

Future<void> _alternarEncerramento(
  BuildContext context,
  WidgetRef ref,
  Grupo grupo,
  int aReceber,
) async {
  final repositorio = ref.read(repositorioProvider);
  if (grupo.encerradoEm != null) {
    await repositorio.definirEncerramento(grupo.id, null);
    return;
  }
  final encerrar = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('Encerrar grupo?'),
      content: Text(
        [
          if (aReceber > 0)
            'Ainda falta receber ${formatarCentavos(aReceber)}.',
          'O grupo vai para Encerrados. Se a limpeza estiver ligada em '
              'Ajustes, os comprovantes dele são apagados '
              '$diasParaGuardarAnexos dias depois. Dá para reabrir.',
        ].join(' '),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: const Text('Encerrar'),
        ),
      ],
    ),
  );
  if (encerrar != true) return;
  await repositorio.definirEncerramento(grupo.id, ref.read(hojeProvider));
}

class TelaGrupo extends ConsumerWidget {
  const TelaGrupo({super.key, required this.grupoId});

  final int grupoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grupo = ref
        .watch(gruposProvider)
        .value
        ?.where((g) => g.grupo.id == grupoId)
        .firstOrNull;
    if (grupo == null) return const Scaffold();
    final gastos = (ref.watch(gastosDeGrupoProvider).value ?? const <Compra>[])
        .where((c) => c.grupoId == grupoId)
        .toList();
    final cobrancas = (ref.watch(cobrancasProvider).value ?? const [])
        .where((c) => c.compra.grupoId == grupoId)
        .toList();
    final total = gastos.fold(0, (soma, c) => soma + c.valorTotal);
    final cobrado = cobrancas.fold(0, (soma, c) => soma + c.cobranca.valor);
    final aReceber = cobrancas.fold(0, (soma, c) => soma + c.saldo);
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(grupo.grupo.nome),
        actions: [
          IconButton(
            tooltip: grupo.grupo.encerradoEm == null
                ? 'Encerrar grupo'
                : 'Reabrir grupo',
            onPressed: () =>
                _alternarEncerramento(context, ref, grupo.grupo, aReceber),
            icon: Icon(
              grupo.grupo.encerradoEm == null ? Icons.archive : Icons.unarchive,
            ),
          ),
          IconButton(
            tooltip: 'Editar grupo',
            onPressed: () => abrirTela(context, FormularioGrupo(grupo: grupo)),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, FormularioGasto(grupo: grupo)),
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
                  for (final (nome, valor) in [
                    ('Gasto total', total),
                    ('Minha parte', total - cobrado),
                    ('Já recebi', cobrado - aReceber),
                    ('Falta receber', aReceber),
                  ])
                    ListTile(
                      dense: true,
                      title: Text(nome),
                      trailing: Text(
                        formatarCentavos(valor),
                        style: textos.titleLarge,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Pessoas (${grupo.totalDePessoas})',
                style: textos.titleLarge,
              ),
            ),
            for (final membro in grupo.membros)
              _linhaDoMembro(context, membro, grupo.grupo, cobrancas),
            SecaoDeAcerto(grupo: grupo, gastos: gastos, cobrancas: cobrancas),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text('Gastos', style: textos.titleLarge),
            ),
            if (gastos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Nenhum gasto ainda.', textAlign: TextAlign.center),
              ),
            for (final gasto in gastos)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  title: Text(gasto.descricao),
                  subtitle: Text(
                    '${formatarCentavos(gasto.valorTotal)} · '
                    '${formatarData(gasto.dataCompra)}',
                  ),
                  children: [
                    for (final item in cobrancas)
                      if (item.compra.id == gasto.id) ItemCobranca(item),
                    TextButton.icon(
                      onPressed: () async {
                        final repositorio = ref.read(repositorioProvider);
                        if (await confirmarExclusao(
                          context,
                          'O gasto, as cobranças e os recebimentos dele serão '
                          'apagados.',
                        )) {
                          await repositorio.excluirCompra(gasto.id);
                        }
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Excluir gasto'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _linhaDoMembro(
    BuildContext context,
    Membro membro,
    Grupo grupo,
    List<CobrancaDetalhada> cobrancas,
  ) {
    final delas = cobrancas.where((c) => c.pessoa.id == membro.pessoa.id);
    final devendo = delas.fold(0, (soma, c) => soma + c.saldo);
    final parte = delas.fold(0, (soma, c) => soma + c.cobranca.valor);
    final cotas = membro.cotas == 1
        ? 'por 1 pessoa'
        : 'por ${membro.cotas} pessoas';
    return ListTile(
      leading: CircleAvatar(
        child: Text(membro.pessoa.nome.characters.first.toUpperCase()),
      ),
      title: Text(membro.pessoa.nome),
      subtitle: Text(
        membro.pessoa.ehEu
            ? 'Paga $cotas'
            : 'Paga $cotas · parte ${formatarCentavos(parte)}\n'
                  'Falta ${formatarCentavos(devendo)}',
      ),
      trailing: devendo > 0
          ? FilledButton(
              onPressed: () => abrirEnvioDoGrupo(context, membro.pessoa, grupo),
              child: const Text('Cobrar'),
            )
          : null,
    );
  }
}
