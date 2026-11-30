import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../comum/componentes.dart';
import 'formulario_grupo.dart';
import 'tela_grupo.dart';

class TelaGrupos extends ConsumerWidget {
  const TelaGrupos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cobrancas = ref.watch(cobrancasProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Grupos e viagens')),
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
                    for (final grupo in grupos)
                      Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: const Icon(Icons.luggage),
                          title: Text(grupo.nome),
                          subtitle: Text(
                            'Falta receber ${formatarCentavos(cobrancas.where((c) => c.compra.grupoId == grupo.id).fold(0, (s, c) => s + c.saldo))}',
                          ),
                          onTap: () => abrirTela(
                            context,
                            TelaGrupo(grupoId: grupo.id),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
