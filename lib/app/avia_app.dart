import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../telas/inicio/tela_inicio.dart';
import '../telas/ajustes/tela_chaves.dart';
import '../telas/contas/tela_contas.dart';
import '../telas/pessoas/tela_pessoas.dart';
import 'provedores.dart';
import 'tema.dart';

class AviaApp extends ConsumerWidget {
  const AviaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Avia!',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: temaAvia(Brightness.light),
      darkTheme: temaAvia(Brightness.dark),
      themeMode: ref.watch(modoDoTemaProvider),
      home: const Principal(),
    );
  }
}

class Principal extends ConsumerStatefulWidget {
  const Principal({super.key});

  @override
  ConsumerState<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends ConsumerState<Principal> {
  late final AppLifecycleListener _cicloDeVida;
  int _aba = 0;

  @override
  void initState() {
    super.initState();
    _cicloDeVida = AppLifecycleListener(
      onResume: () => ref.read(hojeProvider.notifier).atualizar(),
    );
  }

  @override
  void dispose() {
    _cicloDeVida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_aba) {
        0 => const TelaInicio(),
        1 => const TelaContas(),
        2 => const TelaPessoas(),
        _ => const TelaChaves(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (aba) => setState(() => _aba = aba),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Painel'),
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Contas'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Pessoas'),
          NavigationDestination(icon: Icon(Icons.pix), label: 'Pix'),
        ],
      ),
    );
  }
}
