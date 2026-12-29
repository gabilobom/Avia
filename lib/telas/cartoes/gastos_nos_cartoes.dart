import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../dados/banco.dart';
import '../../dominio/faturas.dart';
import '../../dominio/mensagens.dart';
import '../comum/cores.dart';
import '../comum/grafico_de_barras.dart';
import '../comum/valores.dart';

/// Quanto as faturas somaram por mês ou por ano, com cada cartão na sua cor.
/// É a mesma ideia da evolução dos investimentos.
class TelaGastosNosCartoes extends ConsumerWidget {
  const TelaGastosNosCartoes({
    super.key,
    this.cartaoId,
    this.pessoaId,
    this.eu,
  });

  /// Só este cartão; nulo mostra todos os de [pessoaId].
  final int? cartaoId;

  /// Nulo mostra os de todo mundo.
  final int? pessoaId;

  /// Quem é "eu", para o cartão sem dono contar como meu.
  final int? eu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartoes = [
      for (final c
          in ref.watch(cartoesProvider).value ?? const <CartaoDeCredito>[])
        if (cartaoId != null
            ? c.id == cartaoId
            : pessoaId == null || (c.pessoaId ?? eu) == pessoaId)
          c,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          cartaoId == null
              ? 'Gastos nos cartões'
              : cartoes.firstOrNull?.nome ?? 'Cartão',
        ),
        actions: const [BotaoDeVisibilidade()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _Painel(cartoes),
        ),
      ),
    );
  }
}

class _Painel extends ConsumerStatefulWidget {
  const _Painel(this.cartoes);

  final List<CartaoDeCredito> cartoes;

  @override
  ConsumerState<_Painel> createState() => _PainelState();
}

class _PainelState extends ConsumerState<_Painel> {
  bool _porAno = false;

  /// Início do período tocado; nulo é o de hoje.
  DateTime? _escolhido;

  String _nome(DateTime inicio) =>
      _porAno ? '${inicio.year}' : '${nomeDoMes(inicio)} de ${inicio.year}';

  @override
  Widget build(BuildContext context) {
    final hoje = ref.watch(hojeProvider);
    final periodos = faturasPorPeriodo(
      cartoes: {for (final c in widget.cartoes) c.id},
      valores: valoresDasFaturas(
        parcelas: ref.watch(parcelasProvider).value ?? const [],
        boletos: ref.watch(boletosProvider).value ?? const [],
      ),
      hoje: hoje,
      porAno: _porAno,
      quantos: 12,
    );
    final tema = Theme.of(context);
    if (periodos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Ainda não há fatura. Lance o total do mês ou as compras do cartão.',
          textAlign: TextAlign.center,
        ),
      );
    }
    final atual = _porAno
        ? DateTime(hoje.year)
        : DateTime(hoje.year, hoje.month);
    final achado = periodos.indexWhere((p) => p.inicio == _escolhido);
    final indice = achado < 0
        ? periodos.indexWhere((p) => p.inicio == atual)
        : achado;
    final periodo = periodos[indice];
    final anterior = indice == 0 ? null : periodos[indice - 1];
    final usados = [
      for (final c in widget.cartoes)
        if (periodos.any((p) => p.porCartao.containsKey(c.id))) c,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Por mês')),
            ButtonSegment(value: true, label: Text('Por ano')),
          ],
          selected: {_porAno},
          onSelectionChanged: (escolha) => setState(() {
            _porAno = escolha.single;
            _escolhido = null;
          }),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  'Faturas de ${_nome(periodo.inicio)}',
                  style: tema.textTheme.labelLarge,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    mostrarCentavos(periodo.total),
                    style: tema.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (periodo.inicio.isAfter(atual))
                  Text(
                    'Só o que já foi lançado até agora.',
                    style: tema.textTheme.bodySmall,
                  )
                else if (anterior != null)
                  _Comparacao(
                    diferenca: periodo.total - anterior.total,
                    antes: anterior.total,
                    nome: _nome(anterior.inicio),
                  ),
                if (usados.length > 1)
                  for (final c in usados)
                    if (periodo.porCartao[c.id] case final valor?)
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: LegendaDoGrafico(corDoCartao(c), c.nome),
                          ),
                          Text(mostrarCentavos(valor)),
                        ],
                      ),
              ],
            ),
          ),
        ),
        GraficoDeBarras(
          barras: [
            for (final p in periodos)
              BarraDoGrafico(
                _porAno
                    ? '${p.inicio.year}'
                    : nomeDoMes(p.inicio).substring(0, 3),
                p.total,
                [
                  for (final c in usados)
                    (corDoCartao(c), p.porCartao[c.id] ?? 0),
                ],
              ),
          ],
          vazio: 'Nenhuma fatura nestes períodos.',
          escolhido: indice,
          aoTocar: (i) => setState(() => _escolhido = periodos[i].inicio),
        ),
        Column(
          children: [
            for (final (i, p) in periodos.indexed.toList().reversed)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(raioPequeno),
                ),
                selected: i == indice,
                selectedColor: tema.colorScheme.onSurface,
                selectedTileColor: tema.colorScheme.surfaceContainerHighest,
                title: Text(_nome(p.inicio)),
                subtitle: p.inicio.isAfter(atual)
                    ? const Text('já lançado')
                    : null,
                trailing: Text(
                  mostrarCentavos(p.total),
                  style: tema.textTheme.titleSmall,
                ),
                onTap: () => setState(() => _escolhido = p.inicio),
              ),
          ],
        ),
      ],
    );
  }
}

/// Ao contrário do investimento, aqui crescer é que pede atenção.
class _Comparacao extends StatelessWidget {
  const _Comparacao({
    required this.diferenca,
    required this.antes,
    required this.nome,
  });

  final int diferenca;
  final int antes;
  final String nome;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (diferenca == 0) return Text('Igual a $nome');
    final subiu = diferenca > 0;
    final cor = subiu ? tema.colorScheme.error : tema.colorScheme.onSurface;
    final porcento = antes == 0
        ? ''
        : ' (${subiu ? '+' : '-'}'
              '${(diferenca.abs() * 100 / antes).round()}%)';
    return Row(
      spacing: 6,
      children: [
        Icon(
          subiu ? Icons.trending_up : Icons.trending_down,
          size: 20,
          color: cor,
        ),
        Expanded(
          child: Text(
            '${mostrarCentavos(diferenca.abs())} '
            '${subiu ? 'a mais' : 'a menos'} que em $nome$porcento',
            style: tema.textTheme.bodyMedium?.copyWith(color: cor),
          ),
        ),
      ],
    );
  }
}
