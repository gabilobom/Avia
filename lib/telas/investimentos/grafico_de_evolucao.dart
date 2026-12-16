import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/indices.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/investimentos.dart';
import '../comum/valores.dart';

/// Evolução do que foi aplicado (degraus) e do que valia (linha) ao longo do
/// tempo. O eixo vai da primeira data à última, na proporção dos dias.
class GraficoDeEvolucao extends StatelessWidget {
  const GraficoDeEvolucao({super.key, required this.pontos});

  final List<PontoDaEvolucao> pontos;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final estilo = Theme.of(context).textTheme.labelSmall;
    final maior = pontos.fold(
      0,
      (m, p) => math.max(m, math.max(p.aplicado, p.valor)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Row(
          spacing: 16,
          children: [
            _Legenda(cores.outline, 'Aplicado'),
            _Legenda(cores.primary, 'Valia'),
          ],
        ),
        Text(mostrarCentavos(maior), style: estilo),
        SizedBox(
          height: 160,
          child: CustomPaint(
            size: Size.infinite,
            painter: _Evolucao(pontos, cores.primary, cores.outline),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(formatarData(pontos.first.dia), style: estilo),
            Text(formatarData(pontos.last.dia), style: estilo),
          ],
        ),
      ],
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.cor, this.texto);

  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Container(width: 14, height: 4, color: cor),
      Text(texto, style: Theme.of(context).textTheme.labelMedium),
    ],
  );
}

class _Evolucao extends CustomPainter {
  _Evolucao(this.pontos, this.corDoValor, this.corDoAplicado);

  final List<PontoDaEvolucao> pontos;
  final Color corDoValor;
  final Color corDoAplicado;

  @override
  void paint(Canvas canvas, Size size) {
    if (pontos.length < 2) return;
    final maior = pontos
        .fold(0, (m, p) => math.max(m, math.max(p.aplicado, p.valor)))
        .toDouble();
    // O eixo não começa em zero: com o rendimento perto do aplicado, a
    // diferença sumiria numa linha reta no topo.
    final menor = pontos
        .fold(
          maior.toInt(),
          (m, p) => math.min(m, math.min(math.max(0, p.aplicado), p.valor)),
        )
        .toDouble();
    final folga = math.max(1.0, (maior - menor) * 0.1);
    final topo = maior + folga;
    final base = math.max(0.0, menor - folga);
    final faixa = math.max(1.0, topo - base);
    final inicio = pontos.first.dia;
    final dias = math.max(1, pontos.last.dia.difference(inicio).inDays);
    double x(DateTime dia) => dia.difference(inicio).inDays / dias * size.width;
    double y(num valor) => size.height - (valor - base) / faixa * size.height;

    final degraus = Path()
      ..moveTo(x(pontos.first.dia), y(math.max(0, pontos.first.aplicado)));
    var anterior = pontos.first.aplicado;
    for (final p in pontos.skip(1)) {
      degraus
        ..lineTo(x(p.dia), y(math.max(0, anterior)))
        ..lineTo(x(p.dia), y(math.max(0, p.aplicado)));
      anterior = p.aplicado;
    }
    canvas.drawPath(
      degraus,
      Paint()
        ..color = corDoAplicado
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final linha = Path();
    for (final (i, p) in pontos.indexed) {
      final ponto = Offset(x(p.dia), y(p.valor));
      i == 0
          ? linha.moveTo(ponto.dx, ponto.dy)
          : linha.lineTo(ponto.dx, ponto.dy);
    }
    canvas.drawPath(
      linha,
      Paint()
        ..color = corDoValor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    // Com muitos meses as bolinhas virariam uma linha grossa.
    for (final p in pontos.length > 24 ? [pontos.last] : pontos) {
      canvas.drawCircle(
        Offset(x(p.dia), y(p.valor)),
        3.5,
        Paint()..color = corDoValor,
      );
    }
  }

  @override
  bool shouldRepaint(_Evolucao antigo) =>
      antigo.corDoValor != corDoValor ||
      antigo.pontos.length != pontos.length ||
      antigo.pontos.last.valor != pontos.last.valor ||
      antigo.pontos.last.aplicado != pontos.last.aplicado;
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
  Widget build(BuildContext context, WidgetRef ref) {
    final investimentos = [
      for (final i
          in ref.watch(investimentosProvider).value ?? const <Investimento>[])
        if (pessoaId == null || (i.pessoaId ?? eu) == pessoaId) i,
    ];
    final pontos = evolucaoDosInvestimentos(
      investimentos: investimentos,
      movimentos: ref.watch(movimentosDeInvestimentoProvider).value ?? const [],
      valores: ref.watch(valoresDeInvestimentoProvider).value ?? const [],
      hoje: ref.watch(hojeProvider),
      indices: ref.watch(indicesProvider).value ?? const {},
    );
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Evolução dos investimentos'),
        actions: const [BotaoDeVisibilidade()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (pontos.length < 2)
              const Text(
                'Ainda não há o que mostrar. Informe quanto vale cada '
                'investimento de tempos em tempos para ver a evolução.',
              )
            else ...[
              GraficoDeEvolucao(pontos: pontos),
              const SizedBox(height: 16),
              Text(
                'Hoje: aplicado '
                '${mostrarCentavos(math.max(0, pontos.last.aplicado))}, '
                'vale ${mostrarCentavos(pontos.last.valor)}',
                style: tema.textTheme.bodyMedium,
              ),
              Text(
                '${pontos.last.ganho >= 0 ? 'Rendeu' : 'Perdeu'} '
                '${mostrarCentavos(pontos.last.ganho.abs())}',
                style: tema.textTheme.titleMedium?.copyWith(
                  color: pontos.last.ganho < 0 ? tema.colorScheme.error : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A linha passa pelos valores que você informou e, onde há taxa '
                'contratada, pela estimativa com CDI, Selic ou IPCA do Banco '
                'Central. É uma estimativa bruta: confira no extrato.',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
