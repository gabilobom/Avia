import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../servicos/convites.dart';
import '../comum/componentes.dart';

class TelaConvidados extends ConsumerStatefulWidget {
  const TelaConvidados({super.key});

  @override
  ConsumerState<TelaConvidados> createState() => _TelaConvidadosState();
}

class _TelaConvidadosState extends ConsumerState<TelaConvidados> {
  final _email = TextEditingController();
  String? _erro;
  bool _ocupado = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _executar(Future<void> Function() acao) async {
    setState(() => _ocupado = true);
    String? erro;
    try {
      await acao();
    } on Exception {
      erro = 'Não foi possível salvar. Confira a internet e tente de novo.';
    }
    if (!mounted) return;
    setState(() {
      _ocupado = false;
      _erro = erro;
    });
  }

  Future<void> _convidar() async {
    final email = emailValido(_email.text);
    if (email == null) {
      setState(() => _erro = 'Digite um e-mail válido (ex.: nome@gmail.com).');
      return;
    }
    await _executar(() => ref.read(convitesProvider).convidar(email));
    if (_erro == null) _email.clear();
  }

  @override
  Widget build(BuildContext context) {
    final convidados = ref.watch(convidadosProvider);
    return Scaffold(
      appBar: const Cabecalho(
        titulo: 'Quem pode entrar',
        subtitulo: 'Convites por e-mail',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Só quem estiver nesta lista consegue usar o Avia!. A pessoa '
            'precisa entrar com o mesmo e-mail do Google que você convidar.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'E-mail para convidar',
              errorText: _erro,
              suffixIcon: IconButton(
                tooltip: 'Convidar',
                onPressed: _ocupado ? null : _convidar,
                icon: const Icon(Icons.person_add),
              ),
            ),
            onSubmitted: (_) => _convidar(),
          ),
          const SizedBox(height: 16),
          convidados.when(
            data: (lista) => Column(
              children: [
                for (final convidado in lista)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(convidado.dono ? Icons.star : Icons.person),
                    title: Text(convidado.email),
                    subtitle: convidado.dono ? const Text('Você') : null,
                    trailing: convidado.dono
                        ? null
                        : IconButton(
                            tooltip: 'Remover',
                            onPressed: _ocupado
                                ? null
                                : () => _executar(
                                    () => ref
                                        .read(convitesProvider)
                                        .remover(convidado.email),
                                  ),
                            icon: const Icon(Icons.person_remove),
                          ),
                  ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const Text('Não foi possível carregar os convidados.'),
          ),
        ],
      ),
    );
  }
}
