import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/loja.dart';
import '../../servicos/autenticacao.dart';
import '../comum/componentes.dart';
import '../comum/larguras.dart';

class TelaEntrar extends ConsumerStatefulWidget {
  const TelaEntrar({super.key});

  @override
  ConsumerState<TelaEntrar> createState() => _TelaEntrarState();
}

class _TelaEntrarState extends ConsumerState<TelaEntrar> {
  bool _entrando = false;
  String? _erro;

  Future<void> _entrar() async {
    setState(() {
      _entrando = true;
      _erro = null;
    });
    String? erro;
    try {
      await ref.read(autenticacaoProvider).entrar();
    } on EntradaCancelada {
      erro = 'Entrada cancelada.';
    } on Exception catch (falha) {
      debugPrint('Falha ao entrar: $falha');
      erro = 'Não foi possível entrar. Confira a internet e tente de novo.';
    }
    if (!mounted) return;
    setState(() {
      _entrando = false;
      _erro = erro;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final versao = ref.watch(versaoProvider).value ?? '';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LarguraMaxima(
              440,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      const LogoAvia(altura: 88),
                      Text(
                        'Entrar na sua conta',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.headlineSmall,
                      ),
                      const Text(
                        'Boletos e cobranças sempre em dia.',
                        textAlign: TextAlign.center,
                      ),
                      FilledButton.icon(
                        onPressed: _entrando ? null : _entrar,
                        icon: _entrando
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.account_circle),
                        label: const Text('Continuar com Google'),
                      ),
                      if (_erro != null)
                        Text(
                          _erro!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: tema.colorScheme.error),
                        ),
                      Text(
                        'Seus dados ficam neste aparelho e também na nuvem, '
                        'na sua conta. Dá para desligar a nuvem em Ajustes. '
                        'O login registra seu nome e e-mail.',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall,
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(abrirLinkProvider)(politicaDePrivacidade),
                        child: const Text('Política de privacidade'),
                      ),
                      if (versao.isNotEmpty)
                        Text(
                          'Avia! v$versao',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.labelSmall,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
