import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../ajustes/tela_chaves.dart';
import '../comum/componentes.dart';
import '../comum/menu_da_conta.dart';
import 'formulario_pessoa.dart';
import 'tela_extrato.dart';

class TelaPessoas extends ConsumerWidget {
  const TelaPessoas({super.key, this.embutida = false});

  final bool embutida;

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
      appBar: embutida
          ? null
          : Cabecalho(
              titulo: 'Pessoas',
              subtitulo: '$quantidade cadastrada(s)',
              acoes: [
                IconButton(
                  tooltip: 'Minhas chaves Pix',
                  onPressed: () => abrirTela(context, const TelaChaves()),
                  icon: const Icon(Icons.pix),
                ),
                const MenuDaConta(),
              ],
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
          final hoje = ref.watch(hojeProvider);
          final cobrancas = ref.watch(cobrancasProvider).value ?? const [];
          int devendo(int id) => cobrancas
              .where((c) => c.pessoa.id == id)
              .fold(0, (s, c) => s + c.saldo);
          bool atrasada(int id) => cobrancas.any(
            (c) =>
                c.pessoa.id == id &&
                c.saldo > 0 &&
                c.cobranca.vencimento.isBefore(hoje),
          );
          if (pessoas.isEmpty) {
            return const Vazio('Cadastre quem paga ou deve para você.');
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.pix),
                  title: const Text('Minhas chaves Pix'),
                  subtitle: Text(
                    '${ref.watch(chavesPixProvider).value?.length ?? 0} '
                    'chave(s) · vão nas cobranças',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => abrirTela(context, const TelaChaves()),
                ),
              ),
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
                    subtitle: Text(
                      devendo(pessoa.id) == 0
                          ? pessoa.telefone ?? 'Sem telefone'
                          : 'Te deve ${formatarCentavos(devendo(pessoa.id))}'
                                '${atrasada(pessoa.id) ? ' · em atraso' : ''}',
                      style: atrasada(pessoa.id)
                          ? TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            )
                          : null,
                    ),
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
