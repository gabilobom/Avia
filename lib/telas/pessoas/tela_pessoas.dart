import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../comum/componentes.dart';
import 'formulario_pessoa.dart';
import 'tela_extrato.dart';

class TelaPessoas extends ConsumerWidget {
  const TelaPessoas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quantidade =
        ref
            .watch(pessoasProvider)
            .value
            ?.where((p) => p.ativo && !p.ehEu)
            .length ??
        0;
    return Scaffold(
      appBar: Cabecalho(
        titulo: 'Pessoas',
        subtitulo: '$quantidade cadastrada(s)',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioPessoa()),
        icon: const Icon(Icons.person_add),
        label: const Text('Pessoa'),
      ),
      body: Carregado(
        valor: ref.watch(pessoasProvider),
        construir: (todas) {
          final pessoas = todas.where((p) => p.ativo && !p.ehEu).toList();
          if (pessoas.isEmpty) {
            return const Vazio('Cadastre quem paga ou deve para você.');
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final pessoa in pessoas)
                Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(pessoa.nome.characters.first.toUpperCase()),
                    ),
                    title: Text(pessoa.nome),
                    subtitle: Text(pessoa.telefone ?? 'Sem telefone'),
                    onTap: () =>
                        abrirTela(context, TelaExtrato(pessoa: pessoa)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
