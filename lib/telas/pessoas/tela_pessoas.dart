import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../ajustes/tela_chaves.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/larguras.dart';
import '../comum/menu_da_conta.dart';
import 'formulario_pessoa.dart';
import 'meios_da_pessoa.dart';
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
          final ordenadas = [...pessoas]
            ..sort((a, b) {
              if (atrasada(a.id) != atrasada(b.id)) {
                return atrasada(a.id) ? -1 : 1;
              }
              final porValor = devendo(b.id).compareTo(devendo(a.id));
              return porValor != 0
                  ? porValor
                  : a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
            });
          final total = pessoas.fold<int>(0, (s, p) => s + devendo(p.id));
          final devedoras = pessoas.where((p) => devendo(p.id) > 0).length;
          final atrasadas = pessoas.where((p) => atrasada(p.id)).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              _ResumoDasPessoas(
                total: total,
                devedoras: devedoras,
                atrasadas: atrasadas,
              ),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: _Atalho(
                      icone: Icons.pix,
                      titulo: 'Minhas chaves Pix',
                      detalhe:
                          '${ref.watch(chavesPixProvider).value?.length ?? 0} '
                          'chave(s)',
                      aoTocar: () => abrirTela(context, const TelaChaves()),
                    ),
                  ),
                  Expanded(
                    child: _Atalho(
                      icone: Icons.account_balance_wallet,
                      titulo: 'Meus cartões e contas',
                      detalhe: _resumoDosMeios(ref, null),
                      aoTocar: () => abrirTela(context, const TelaMeusMeios()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              EmColunas(
                minimo: 320,
                filhos: [
                  for (final pessoa in ordenadas)
                    _CartaoDaPessoa(
                      pessoa: pessoa,
                      devendo: devendo(pessoa.id),
                      atrasada: atrasada(pessoa.id),
                      cartoes: (ref.watch(cartoesProvider).value ?? const [])
                          .where((c) => c.pessoaId == pessoa.id)
                          .length,
                      contas:
                          (ref.watch(contasBancariasProvider).value ?? const [])
                              .where((c) => c.pessoaId == pessoa.id)
                              .length,
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

String _resumoDosMeios(WidgetRef ref, int? pessoaId, [String? alternativa]) {
  final cartoes = (ref.watch(cartoesProvider).value ?? const [])
      .where((c) => c.pessoaId == pessoaId)
      .length;
  final contas = (ref.watch(contasBancariasProvider).value ?? const [])
      .where((c) => c.pessoaId == pessoaId)
      .length;
  final partes = [
    if (cartoes > 0) '$cartoes cartão(ões)',
    if (contas > 0) '$contas conta(s)',
  ];
  if (partes.isNotEmpty) return partes.join(' · ');
  return alternativa ??
      (pessoaId == null ? 'Nenhum cadastrado' : 'Sem telefone');
}

class _ResumoDasPessoas extends StatelessWidget {
  const _ResumoDasPessoas({
    required this.total,
    required this.devedoras,
    required this.atrasadas,
  });

  final int total;
  final int devedoras;
  final int atrasadas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text('As pessoas te devem', style: tema.textTheme.labelLarge),
            Text(mostrarCentavos(total), style: tema.textTheme.headlineMedium),
            Text(
              total == 0
                  ? 'Ninguém te deve nada agora.'
                  : '$devedoras pessoa(s) com valor em aberto'
                        '${atrasadas > 0 ? ' · $atrasadas em atraso' : ''}',
              style: tema.textTheme.bodySmall?.copyWith(
                color: atrasadas > 0 ? tema.colorScheme.error : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Atalho extends StatelessWidget {
  const _Atalho({
    required this.icone,
    required this.titulo,
    required this.detalhe,
    required this.aoTocar,
  });

  final IconData icone;
  final String titulo;
  final String detalhe;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Icon(icone, color: tema.colorScheme.tertiary),
              Text(titulo, style: tema.textTheme.titleSmall),
              Text(
                detalhe,
                style: tema.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartaoDaPessoa extends StatelessWidget {
  const _CartaoDaPessoa({
    required this.pessoa,
    required this.devendo,
    required this.atrasada,
    required this.cartoes,
    required this.contas,
  });

  final Pessoa pessoa;
  final int devendo;
  final bool atrasada;
  final int cartoes;
  final int contas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final cor =
        coresDisponiveis[pessoa.nome.hashCode.abs() % coresDisponiveis.length];
    Widget marca(IconData icone, String texto) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(icone, size: 14, color: cores.onSurfaceVariant),
        Text(texto, style: tema.textTheme.labelSmall),
      ],
    );
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => abrirTela(context, TelaExtrato(pessoa: pessoa)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            spacing: 14,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: cor,
                foregroundColor: Colors.white,
                child: Text(
                  pessoa.nome.characters.first.toUpperCase(),
                  style: tema.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(pessoa.nome, style: tema.textTheme.titleMedium),
                    if (devendo > 0)
                      Text(
                        'Te deve ${mostrarCentavos(devendo)}'
                        '${atrasada ? ' · em atraso' : ''}',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: atrasada ? cores.error : cores.tertiary,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    else
                      Text(
                        pessoa.telefone ?? 'Sem telefone',
                        style: tema.textTheme.bodySmall,
                      ),
                    if (cartoes > 0 || contas > 0 || pessoa.email != null)
                      Wrap(
                        spacing: 12,
                        children: [
                          if (cartoes > 0) marca(Icons.credit_card, '$cartoes'),
                          if (contas > 0)
                            marca(Icons.account_balance, '$contas'),
                          if (pessoa.email != null)
                            Tooltip(
                              message: 'Compartilha parcelas (${pessoa.email})',
                              child: marca(Icons.sync, 'compartilha'),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
