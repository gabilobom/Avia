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
        _Barras(
          periodos: periodos,
          escolhido: indice,
          rotulo: _curto,
          total: _visao == _Visao.total,
          aoTocar: (i) => setState(() => _escolhido = periodos[i].fim),
        ),
        if (_visao == _Visao.total)
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _Legenda(tema.colorScheme.outline, 'O que você aplicou'),
              _Legenda(corDoGanho(context, 1), 'O que rendeu até ali'),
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

class _Legenda extends StatelessWidget {
  const _Legenda(this.cor, this.texto);

  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Text(texto, style: Theme.of(context).textTheme.labelMedium),
    ],
  );
}

/// Uma barra por período. No rendimento ela sobe ou desce a partir do zero;
/// no total, a parte de baixo é o aplicado e a de cima o que rendeu.
class _Barras extends StatelessWidget {
  const _Barras({
    required this.periodos,
    required this.escolhido,
    required this.rotulo,
    required this.total,
    required this.aoTocar,
  });

  final List<PeriodoDeRendimento> periodos;
  final int escolhido;
  final String Function(DateTime fim) rotulo;
  final bool total;
  final ValueChanged<int> aoTocar;

  static const _altura = 180.0;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final estilo = Theme.of(context).textTheme.labelSmall;
    final valores = [for (final p in periodos) total ? p.valor : p.rendeu];
    final maior = valores.fold(0, math.max);
    // O total nunca é negativo; só o rendimento desce do zero.
    final menor = valores.fold(0, math.min);
    final faixa = math.max(1, maior - menor);
    final zero = _altura * maior / faixa;

    return LayoutBuilder(
      builder: (context, limites) {
        // Um rótulo a cada tantas barras, para não se atropelarem.
        final largura = limites.maxWidth / periodos.length;
        final precisa = MediaQuery.textScalerOf(context).scale(40);
        final pular = math.max(1, (precisa / largura).ceil());
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              maior == 0 && menor == 0
                  ? 'Nada rendeu nestes períodos.'
                  : 'Maior: ${mostrarCentavos(maior)}',
              style: estilo,
            ),
            SizedBox(
              height: _altura,
              child: Stack(
                children: [
                  for (final y in {0.0, zero, _altura - 1})
                    Positioned(
                      top: math.min(y, _altura - 1),
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 1,
                        color: cores.outlineVariant.withValues(
                          alpha: y == zero ? 1 : 0.4,
                        ),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, p) in periodos.indexed)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: i == escolhido,
                            label:
                                '${rotulo(p.fim)}: '
                                '${mostrarCentavos(valores[i])}',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => aoTocar(i),
                              child: Container(
                                color: i == escolhido
                                    ? cores.surfaceContainerHighest
                                    : null,
                                padding: EdgeInsets.symmetric(
                                  horizontal: math.min(6, largura * 0.15),
                                ),
                                child: _barra(
                                  context,
                                  p,
                                  valores[i],
                                  faixa,
                                  zero,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                for (final (i, p) in periodos.indexed)
                  Expanded(
                    child: (periodos.length - 1 - i) % pular != 0
                        ? const SizedBox.shrink()
                        : SizedBox(
                            height: 16,
                            child: OverflowBox(
                              minWidth: 0,
                              maxWidth: math.max(largura, precisa * 1.5),
                              child: Text(
                                rotulo(p.fim),
                                maxLines: 1,
                                softWrap: false,
                                style: estilo,
                              ),
                            ),
                          ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _barra(
    BuildContext context,
    PeriodoDeRendimento p,
    int valor,
    int faixa,
    double zero,
  ) {
    // Um risco mínimo: período que rendeu pouco não pode parecer sem nada.
    final altura = valor == 0
        ? 0.0
        : math.max(2.0, _altura * valor.abs() / faixa);
    final verde = corDoGanho(context, valor);
    final Widget corpo;
    if (total) {
      final base = p.aplicado.clamp(0, p.valor);
      corpo = Column(
        children: [
          Expanded(
            flex: math.max(0, p.valor - base),
            child: Container(color: corDoGanho(context, 1)),
          ),
          Expanded(
            flex: base,
            child: Container(color: Theme.of(context).colorScheme.outline),
          ),
        ],
      );
    } else {
      corpo = Container(color: verde);
    }
    return Padding(
      padding: EdgeInsets.only(top: valor >= 0 ? zero - altura : zero),
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: altura,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(valor >= 0 ? 4 : 0),
              bottom: Radius.circular(valor < 0 ? 4 : 0),
            ),
            child: corpo,
          ),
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
