import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../telas/inicio/tela_inicio.dart';
import '../telas/boletos/tela_boletos.dart';
import '../telas/cobrancas/tela_cobrancas.dart';
import '../telas/pessoas/tela_pessoas.dart';
import 'provedores.dart';

class AviaApp extends StatelessWidget {
  const AviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Avia!',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
      ),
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
        1 => const TelaBoletos(),
        2 => const TelaCobrancas(),
        _ => const TelaPessoas(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (aba) => setState(() => _aba = aba),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Boletos'),
          NavigationDestination(icon: Icon(Icons.pix), label: 'Cobranças'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Pessoas'),
        ],
      ),
    );
  }
}
