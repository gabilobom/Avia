import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'valores.dart';

/// Uma barra do gráfico. As [fatias] dividem a altura dela, de cima para baixo,
/// na proporção dos números.
class BarraDoGrafico {
  const BarraDoGrafico(this.rotulo, this.valor, this.fatias);

  final String rotulo;
  final int valor;
  final List<(Color, int)> fatias;
}

class LegendaDoGrafico extends StatelessWidget {
  const LegendaDoGrafico(this.cor, this.texto, {super.key});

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

/// Barras que sobem ou descem a partir do zero, uma por período. Tocar numa
/// escolhe o período.
class GraficoDeBarras extends StatelessWidget {
  const GraficoDeBarras({
    super.key,
    required this.barras,
    required this.escolhido,
    required this.aoTocar,
    required this.vazio,
  });

  final List<BarraDoGrafico> barras;
  final int escolhido;
  final ValueChanged<int> aoTocar;

  /// O que dizer quando todas são zero.
  final String vazio;

  static const _altura = 180.0;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final estilo = Theme.of(context).textTheme.labelSmall;
    final maior = barras.fold(0, (m, b) => math.max(m, b.valor));
    final menor = barras.fold(0, (m, b) => math.min(m, b.valor));
    final faixa = math.max(1, maior - menor);
    final zero = _altura * maior / faixa;

    return LayoutBuilder(
      builder: (context, limites) {
        // Um rótulo a cada tantas barras, para não se atropelarem.
        final largura = limites.maxWidth / barras.length;
        final precisa = MediaQuery.textScalerOf(context).scale(40);
        final pular = math.max(1, (precisa / largura).ceil());
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              maior == 0 && menor == 0
                  ? vazio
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
                      for (final (i, barra) in barras.indexed)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: i == escolhido,
                            label:
                                '${barra.rotulo}: '
                                '${mostrarCentavos(barra.valor)}',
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
                                child: _desenhar(barra, faixa, zero),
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
                for (final (i, barra) in barras.indexed)
                  Expanded(
                    child: (barras.length - 1 - i) % pular != 0
                        ? const SizedBox.shrink()
                        : SizedBox(
                            height: 16,
                            child: OverflowBox(
                              minWidth: 0,
                              maxWidth: math.max(largura, precisa * 1.5),
                              child: Text(
                                barra.rotulo,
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

  Widget _desenhar(BarraDoGrafico barra, int faixa, double zero) {
    final valor = barra.valor;
    // Um risco mínimo: valor pequeno não pode parecer sem nada.
    final altura = valor == 0
        ? 0.0
        : math.max(2.0, _altura * valor.abs() / faixa);
    return Padding(
      padding: EdgeInsets.only(
        top: valor >= 0 ? math.max(0, zero - altura) : zero,
      ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (cor, parte) in barra.fatias)
                  if (parte > 0)
                    Expanded(
                      flex: parte,
                      child: ColoredBox(color: cor),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
