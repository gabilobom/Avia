import 'package:material_ui/material_ui.dart';

import '../ajustes/tela_chaves.dart';
import '../comum/componentes.dart';
import '../comum/larguras.dart';
import '../comum/menu_da_conta.dart';
import '../grupos/tela_grupos.dart';
import 'tela_pessoas.dart';

class TelaPessoasEGrupos extends StatelessWidget {
  const TelaPessoasEGrupos({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Pessoas e grupos'),
        actions: [
          IconButton(
            tooltip: 'Minhas chaves Pix',
            onPressed: () => abrirTela(context, const TelaChaves()),
            icon: const Icon(Icons.pix),
          ),
          const MenuDaConta(),
        ],
        bottom: TabBar(
          isScrollable: telaLarga(context),
          tabAlignment: telaLarga(context) ? TabAlignment.start : null,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'Pessoas'),
            Tab(icon: Icon(Icons.luggage), text: 'Grupos'),
          ],
        ),
      ),
      body: const TabBarView(
        children: [TelaPessoas(embutida: true), TelaGrupos(embutida: true)],
      ),
    ),
  );
}
