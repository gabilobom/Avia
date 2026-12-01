import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';
import '../comum/menu_da_conta.dart';
import 'formulario_grupo.dart';
import 'tela_grupo.dart';

class TelaGrupos extends ConsumerWidget {
  const TelaGrupos({super.key, this.embutida = false});

  final bool embutida;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: embutida
          ? null
          : AppBar(
              title: const Text('Grupos e viagens'),
              actions: const [MenuDaConta()],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioGrupo()),
        icon: const Icon(Icons.group_add),
        label: const Text('Grupo'),
      ),
      body: SafeArea(
        child: Carregado(
          valor: ref.watch(gruposProvider),
          construir: (grupos) => grupos.isEmpty
              ? const Vazio(
                  'Crie um grupo para dividir os gastos de uma viagem.',
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    for (final item in grupos)
                      if (item.grupo.encerradoEm == null) _CartaoDoGrupo(item),
                    if (grupos.any((g) => g.grupo.encerradoEm != null)) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text(
                          'Encerrados',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      for (final item in grupos)
                        if (item.grupo.encerradoEm != null)
                          _CartaoDoGrupo(item),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _CartaoDoGrupo extends StatelessWidget {
  const _CartaoDoGrupo(this.item);

  final GrupoComMembros item;

  @override
  Widget build(BuildContext context) {
    final encerrado = item.grupo.encerradoEm;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.luggage),
        title: Text(item.grupo.nome),
        subtitle: Text(
          '${encerrado == null ? '' : 'Encerrado em ${formatarData(encerrado)} · '}'
          '${item.totalDePessoas} pessoa(s): '
          '${item.membros.map((m) => m.pessoa.nome).join(', ')}',
        ),
        onTap: () => abrirTela(context, TelaGrupo(grupoId: item.grupo.id)),
      ),
    );
  }
}
