import '../comum/valores.dart';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/financas.dart';

const coresDosGraficos = [
  Color(0xFFD16022),
  Color(0xFFEFA831),
  Color(0xFF8C4A2F),
  Color(0xFF4F8A6B),
  Color(0xFF3F6E9A),
  Color(0xFF9B5DA6),
  Color(0xFFB8A188),
];

class GraficoPizza extends StatelessWidget {
  const GraficoPizza({super.key, required this.fatias, this.cores = const {}});

  final List<(String, int)> fatias;
  final Map<String, Color> cores;

  @override
  Widget build(BuildContext context) {
    final total = fatias.fold(0, (s, f) => s + f.$2);
    if (total <= 0) return const Text('Sem gastos para mostrar.');
    final corDaFatia = [
      for (final (i, (nome, _)) in fatias.indexed)
        cores[nome] ?? coresDosGraficos[i % coresDosGraficos.length],
    ];
    return Column(
      spacing: 12,
      children: [
        SizedBox(
          height: 180,
          child: CustomPaint(
            size: Size.infinite,
            painter: _Pizza(
              [for (final f in fatias) f.$2 / total],
              corDaFatia,
              Theme.of(context).colorScheme.surfaceContainer,
            ),
          ),
        ),
        for (final (i, (nome, valor)) in fatias.indexed)
          Row(
            spacing: 8,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: corDaFatia[i],
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(child: Text(nome)),
              Text(
                '${mostrarCentavos(valor)} · '
                '${(valor * 100 / total).round()}%',
              ),
            ],
          ),
      ],
    );
  }
}

class _Pizza extends CustomPainter {
  _Pizza(this.partes, this.cores, this.fundo);

  final List<double> partes;
  final List<Color> cores;
  final Color fundo;

  @override
  void paint(Canvas canvas, Size size) {
    final raio = math.min(size.width, size.height) / 2;
    final area = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: raio,
    );
    var inicio = -math.pi / 2;
    for (final (i, parte) in partes.indexed) {
      final angulo = parte * 2 * math.pi;
      canvas.drawArc(area, inicio, angulo, true, Paint()..color = cores[i]);
      inicio += angulo;
    }
    canvas.drawCircle(area.center, raio * 0.55, Paint()..color = fundo);
  }

  @override
  bool shouldRepaint(_Pizza antigo) =>
      antigo.partes.toString() != partes.toString() ||
      antigo.cores.toString() != cores.toString() ||
      antigo.fundo != fundo;
}

class GraficoEntradasSaidas extends StatelessWidget {
  const GraficoEntradasSaidas({super.key, required this.meses});

  final List<(String, int, int)> meses;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final maior = meses.fold(1, (m, x) => math.max(m, math.max(x.$2, x.$3)));
    Widget barra(int valor, Color cor) => Container(
      width: 12,
      height: 120 * valor / maior,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
    return Column(
      spacing: 8,
      children: [
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (nome, entrada, saida) in meses)
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 2,
                      children: [
                        barra(entrada, const Color(0xFF4F8A6B)),
                        barra(saida, cores.tertiary),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(nome, style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
            ],
          ),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            _Legenda(Color(0xFF4F8A6B), 'Entradas'),
            _Legenda(Color(0xFFD16022), 'Saídas'),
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
    spacing: 4,
    children: [
      Container(width: 12, height: 12, color: cor),
      Text(texto),
    ],
  );
}

class GraficoLinha extends StatelessWidget {
  const GraficoLinha({super.key, required this.pontos});

  final List<(String, int)> pontos;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Column(
      spacing: 4,
      children: [
        SizedBox(
          height: 140,
          child: CustomPaint(
            size: Size.infinite,
            painter: _Linha(
              [for (final p in pontos) p.$2],
              cores.tertiary,
              cores.outlineVariant,
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (nome, _) in pontos)
              Text(nome, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
        Text(
          'Último: ${mostrarCentavos(pontos.isEmpty ? 0 : pontos.last.$2)}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }
}

class _Linha extends CustomPainter {
  _Linha(this.valores, this.cor, this.eixo);

  final List<int> valores;
  final Color cor;
  final Color eixo;

  @override
  void paint(Canvas canvas, Size size) {
    if (valores.isEmpty) return;
    final maior = valores.reduce(math.max).toDouble();
    final menor = math.min(0, valores.reduce(math.min)).toDouble();
    final faixa = math.max(1.0, maior - menor);
    double y(num valor) => size.height - (valor - menor) / faixa * size.height;
    final passo = valores.length == 1 ? 0.0 : size.width / (valores.length - 1);
    canvas.drawLine(
      Offset(0, y(0)),
      Offset(size.width, y(0)),
      Paint()
        ..color = eixo
        ..strokeWidth = 1,
    );
    final caminho = Path();
    for (final (i, valor) in valores.indexed) {
      final ponto = Offset(i * passo, y(valor));
      i == 0
          ? caminho.moveTo(ponto.dx, ponto.dy)
          : caminho.lineTo(ponto.dx, ponto.dy);
      canvas.drawCircle(ponto, 4, Paint()..color = cor);
    }
    canvas.drawPath(
      caminho,
      Paint()
        ..color = cor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Linha antigo) =>
      antigo.valores.toString() != valores.toString() || antigo.cor != cor;
}

/// Destaque do orçamento para o topo de Finanças: diz quanto passou, não só a
/// barra colorida, porque "passou R$ 150" é o que faz alguém mudar o resto do
/// mês. Recebe o resultado de [orcamentosEstourados] e some quando está vazio.
class DestaqueDoOrcamento extends StatelessWidget {
  const DestaqueDoOrcamento(this.usos, {super.key});

  final List<UsoDoOrcamento> usos;

  static String texto(UsoDoOrcamento uso) => uso.estourou
      ? '${uso.categoria}: ${mostrarCentavos(uso.gasto)} de '
            '${mostrarCentavos(uso.limite)} '
            '(passou ${mostrarCentavos(uso.excedente)})'
      : '${uso.categoria}: ${(uso.proporcao * 100).floor()}% do limite';

  @override
  Widget build(BuildContext context) {
    if (usos.isEmpty) return const SizedBox.shrink();
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: tema.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              usos.any((u) => u.estourou)
                  ? 'Orçamento estourado'
                  : 'Orçamento perto do limite',
              style: tema.textTheme.titleMedium?.copyWith(
                color: tema.colorScheme.onErrorContainer,
              ),
            ),
            for (final uso in usos)
              Row(
                spacing: 8,
                children: [
                  Icon(
                    uso.estourou ? Icons.error : Icons.warning_amber,
                    size: 18,
                    color: tema.colorScheme.onErrorContainer,
                  ),
                  Expanded(
                    child: Text(
                      texto(uso),
                      style: TextStyle(
                        color: tema.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
