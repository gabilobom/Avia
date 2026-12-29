import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/indices.dart';
import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/investimentos.dart';
import '../../dominio/mensagens.dart';
import '../comum/grafico_de_barras.dart';
import '../comum/valores.dart';

/// O que o gráfico mostra: quanto cresceu em cada período ou quanto havia.
enum _Visao {
  rendimento('Quanto rendeu'),
  total('Total guardado');

  const _Visao(this.rotulo);
  final String rotulo;
}

/// Quantos períodos cabem no gráfico sem virar um borrão.
const _quantos = {Passo.dia: 22, Passo.mes: 12, Passo.ano: 10};

String _comSinal(int centavos) =>
    '${centavos < 0 ? '-' : '+'}${mostrarCentavos(centavos.abs())}';

String _porcento(double fracao) =>
    '${fracao > 0 ? '+' : ''}'
    '${(fracao * 100).toStringAsFixed(2).replaceAll('.', ',')}%';

Color corDoGanho(BuildContext context, int ganho) {
  final cores = Theme.of(context).colorScheme;
  if (ganho < 0) return cores.error;
  if (ganho == 0) return cores.onSurfaceVariant;
  return cores.brightness == Brightness.dark
      ? const Color(0xFF7BD8A2)
      : const Color(0xFF1B7A4B);
}

/// A evolução por dia, mês ou ano: o gráfico, o período escolhido em destaque
/// comparado com o anterior, e a lista com os números.
class PainelDeEvolucao extends ConsumerStatefulWidget {
  const PainelDeEvolucao({super.key, required this.investimentos});

  final List<Investimento> investimentos;

  @override
  ConsumerState<PainelDeEvolucao> createState() => _PainelDeEvolucaoState();
}

class _PainelDeEvolucaoState extends ConsumerState<PainelDeEvolucao> {
  Passo _passo = Passo.mes;
  _Visao _visao = _Visao.rendimento;

  /// Fim do período tocado; nulo é o mais recente.
  DateTime? _escolhido;

  String _nome(DateTime fim) => switch (_passo) {
    Passo.dia => formatarData(fim),
    Passo.mes => '${nomeDoMes(fim)} de ${fim.year}',
    Passo.ano => '${fim.year}',
  };

  String _curto(DateTime fim) => switch (_passo) {
    Passo.dia => formatarData(fim).substring(0, 5),
    Passo.mes => nomeDoMes(fim).substring(0, 3),
    Passo.ano => '${fim.year}',
  };

  @override
  Widget build(BuildContext context) {
    final hoje = ref.watch(hojeProvider);
    final periodos = evolucaoPorPeriodo(
      investimentos: widget.investimentos,
      movimentos: ref.watch(movimentosDeInvestimentoProvider).value ?? const [],
      valores: ref.watch(valoresDeInvestimentoProvider).value ?? const [],
      hoje: hoje,
      passo: _passo,
      quantos: _quantos[_passo]!,
      indices: ref.watch(indicesProvider).value ?? const {},
    );
    final tema = Theme.of(context);
    if (periodos.isEmpty) {
      return Text(
        'Ainda não há o que mostrar: nada foi aplicado.',
        style: tema.textTheme.bodySmall,
      );
    }
    final achado = periodos.indexWhere((p) => p.fim == _escolhido);
    final indice = achado < 0 ? periodos.length - 1 : achado;
    final atual = periodos[indice];
    final anterior = indice == 0 ? null : periodos[indice - 1];
    final cor = corDoGanho(context, atual.rendeu);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SegmentedButton<Passo>(
          showSelectedIcon: false,
          segments: [
            for (final passo in Passo.values)
              ButtonSegment(
                value: passo,
                label: Text('Por ${passo.rotulo.toLowerCase()}'),
              ),
          ],
          selected: {_passo},
          onSelectionChanged: (escolha) => setState(() {
            _passo = escolha.single;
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
                  '${atual.rendeu < 0 ? 'Perdeu' : 'Rendeu'} em '
                  '${_nome(atual.fim)}',
                  style: tema.textTheme.labelLarge,
                ),
                Row(
                  spacing: 8,
                  children: [
                    Icon(
                      atual.rendeu < 0
                          ? Icons.trending_down
                          : atual.rendeu == 0
                          ? Icons.trending_flat
                          : Icons.trending_up,
                      color: cor,
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _comSinal(atual.rendeu),
                          style: tema.textTheme.headlineMedium?.copyWith(
                            color: cor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    if (atual.percentual case final fracao?)
                      Text(
                        _porcento(fracao),
                        style: tema.textTheme.titleMedium?.copyWith(color: cor),
                      ),
                  ],
                ),
                if (anterior != null)
                  Text(
                    _comparar(atual.rendeu - anterior.rendeu, anterior.fim),
                    style: tema.textTheme.bodyMedium,
                  ),
                Text(
                  [
                    'Total ${mostrarCentavos(atual.valor)}',
                    if (atual.movimentado > 0)
                      'entrou ${mostrarCentavos(atual.movimentado)}',
                    if (atual.movimentado < 0)
                      'saiu ${mostrarCentavos(-atual.movimentado)}',
                  ].join(' · '),
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        SegmentedButton<_Visao>(
          showSelectedIcon: false,
          segments: [
            for (final visao in _Visao.values)
              ButtonSegment(value: visao, label: Text(visao.rotulo)),
          ],
          selected: {_visao},
          onSelectionChanged: (escolha) =>
              setState(() => _visao = escolha.single),
        ),
        GraficoDeBarras(
          barras: [
            for (final p in periodos)
              if (_visao == _Visao.total)
                BarraDoGrafico(_curto(p.fim), p.valor, [
                  // De cima para baixo: o que rendeu em cima do aplicado.
                  (corDoGanho(context, 1), p.valor - _base(p)),
                  (tema.colorScheme.outline, _base(p)),
                ])
              else
                BarraDoGrafico(_curto(p.fim), p.rendeu, [
                  (corDoGanho(context, p.rendeu), 1),
                ]),
          ],
          vazio: 'Nada rendeu nestes períodos.',
          escolhido: indice,
          aoTocar: (i) => setState(() => _escolhido = periodos[i].fim),
        ),
        if (_visao == _Visao.total)
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              LegendaDoGrafico(tema.colorScheme.outline, 'O que você aplicou'),
              LegendaDoGrafico(corDoGanho(context, 1), 'O que rendeu até ali'),
            ],
          ),
        Column(
          children: [
            for (final (i, p) in periodos.indexed.toList().reversed)
              _Linha(
                nome: _nome(p.fim),
                periodo: p,
                escolhido: i == indice,
                aoTocar: () => setState(() => _escolhido = p.fim),
              ),
          ],
        ),
        if (periodos.any((p) => p.ajustado))
          Text(
            '* Você informou o valor do extrato nesse período: o número inclui '
            'o acerto entre a estimativa do app e o extrato.',
            style: tema.textTheme.bodySmall,
          ),
        Text(
          'Onde há taxa contratada, o app estima com CDI, Selic ou IPCA do '
          'Banco Central. É bruto, sem IR: confira no extrato. Aportes e '
          'resgates não contam como rendimento.',
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }

  int _base(PeriodoDeRendimento p) => p.aplicado.clamp(0, math.max(0, p.valor));

  String _comparar(int diferenca, DateTime anterior) => diferenca == 0
      ? 'Igual a ${_nome(anterior)}'
      : '${mostrarCentavos(diferenca.abs())} '
            '${diferenca > 0 ? 'a mais' : 'a menos'} que em '
            '${_nome(anterior)}';
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.nome,
    required this.periodo,
    required this.escolhido,
    required this.aoTocar,
  });

  final String nome;
  final PeriodoDeRendimento periodo;
  final bool escolhido;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = corDoGanho(context, periodo.rendeu);
    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(raioPequeno),
      child: Container(
        decoration: BoxDecoration(
          color: escolhido ? tema.colorScheme.surfaceContainerHighest : null,
          borderRadius: BorderRadius.circular(raioPequeno),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$nome${periodo.ajustado ? ' *' : ''}'),
                  Text(
                    'Total ${mostrarCentavos(periodo.valor)}',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _comSinal(periodo.rendeu),
                  style: tema.textTheme.titleSmall?.copyWith(color: cor),
                ),
                if (periodo.percentual case final fracao?)
                  Text(
                    _porcento(fracao),
                    style: tema.textTheme.bodySmall?.copyWith(color: cor),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Evolução de todos os investimentos de uma pessoa (ou de todas), vinda do
/// resumo do Início.
class TelaEvolucao extends ConsumerWidget {
  const TelaEvolucao({super.key, required this.pessoaId, required this.eu});

  /// Nulo mostra todos.
  final int? pessoaId;

  /// Quem é "eu", para o investimento sem dono contar como meu.
  final int? eu;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Evolução'),
      actions: const [BotaoDeVisibilidade()],
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: PainelDeEvolucao(
          investimentos: [
            for (final i
                in ref.watch(investimentosProvider).value ??
                    const <Investimento>[])
              if (pessoaId == null || (i.pessoaId ?? eu) == pessoaId) i,
          ],
        ),
      ),
    ),
  );
}
