import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/tema.dart';

/// A partir daqui (tablet em pé) o menu vai para o lado.
const larguraDeTablet = 700.0;

/// A partir daqui (tablet deitado, notebook) o menu mostra os nomes ao lado.
const larguraDeNotebook = 1100.0;

/// O quanto cabe na tela para separar o conteúdo em duas colunas.
const larguraDeDuasColunas = 860.0;

const _larguraDoPainel = 680.0;

/// Celular deitado é largo mas baixo: continua com o layout de celular.
/// Dentro de um painel vale o tamanho do painel, não o da janela.
bool telaLarga(BuildContext context) {
  final tamanho = MediaQuery.sizeOf(context);
  return tamanho.width >= larguraDeTablet && tamanho.height >= 480;
}

/// Centraliza e impede que o conteúdo estique numa tela grande.
class LarguraMaxima extends StatelessWidget {
  const LarguraMaxima(this.largura, {super.key, required this.child});

  final double largura;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: largura),
      child: child,
    ),
  );
}

/// Avisos do rodapé soltos e com a largura contida. É pela margem, e não pela
/// `width` do tema, que quebra a animação quando a janela muda de tamanho.
class AvisosFlutuantes extends StatelessWidget {
  const AvisosFlutuantes({
    super.key,
    required this.margem,
    required this.child,
  });

  final double margem;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Theme(
      data: tema.copyWith(
        snackBarTheme: tema.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          insetPadding: EdgeInsets.fromLTRB(margem, 8, margem, 16),
        ),
      ),
      child: child,
    );
  }
}

/// Os itens em quantas colunas couberem, cada uma com pelo menos [minimo].
/// Onde só cabe uma, é uma coluna comum.
class EmColunas extends StatelessWidget {
  const EmColunas({
    super.key,
    required this.minimo,
    required this.filhos,
    this.espaco = 12,
    this.espacoVertical = 0,
  });

  final double minimo;
  final double espaco;
  final double espacoVertical;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, limites) {
      final colunas = math.max(
        1,
        ((limites.maxWidth + espaco) / (minimo + espaco)).floor(),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: espacoVertical,
        children: [
          for (var i = 0; i < filhos.length; i += colunas)
            if (colunas == 1)
              filhos[i]
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: espaco,
                children: [
                  for (var j = i; j < i + colunas; j++)
                    Expanded(
                      child: j < filhos.length
                          ? filhos[j]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
        ],
      );
    },
  );
}

/// Uma tela aberta por cima da atual. Na tela larga vira um painel no centro,
/// com o que estava atrás ainda à vista; no celular ocupa tudo.
Route<void> rotaDaTela(BuildContext context, Widget tela) =>
    // O tamanho é o do navegador: quem abre de dentro de um painel também
    // abre outro painel.
    telaLarga(Navigator.of(context).context)
    ? _RotaDePainel(tela)
    : MaterialPageRoute<void>(builder: (_) => tela);

class _RotaDePainel extends PageRoute<void> {
  // `fullscreenDialog` troca a seta de voltar por um X. Tocar fora não fecha:
  // num formulário isso jogaria fora o que já foi digitado.
  _RotaDePainel(this.tela) : super(fullscreenDialog: true);

  final Widget tela;

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  Color get barrierColor => Colors.black54;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _Painel(tela);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curva = CurveTween(curve: Curves.easeOutCubic).animate(animation);
    return FadeTransition(
      opacity: curva,
      child: ScaleTransition(
        scale: Tween(begin: 0.97, end: 1.0).animate(curva),
        child: child,
      ),
    );
  }
}

class _Painel extends StatelessWidget {
  const _Painel(this.tela);

  final Widget tela;

  @override
  Widget build(BuildContext context) {
    final dados = MediaQuery.of(context);
    // A janela pode encolher com o painel aberto: aí ele ocupa tudo. A
    // estrutura não muda, para não perder o que está sendo preenchido.
    final larga = telaLarga(context);
    final margem = larga
        ? const EdgeInsets.all(24) + dados.viewInsets + dados.padding
        : EdgeInsets.zero;
    return Padding(
      padding: margem,
      child: Center(
        child: ConstrainedBox(
          constraints: larga
              ? const BoxConstraints(maxWidth: _larguraDoPainel, maxHeight: 860)
              : const BoxConstraints(),
          child: Material(
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(larga ? raioGrande : 0),
            child: LayoutBuilder(
              builder: (_, limites) => MediaQuery(
                data: larga
                    ? dados.copyWith(
                        size: limites.biggest,
                        padding: EdgeInsets.zero,
                        viewPadding: EdgeInsets.zero,
                        viewInsets: EdgeInsets.zero,
                      )
                    : dados,
                // Sem isto o botão flutuante da tela de trás voaria para cá.
                child: HeroMode(
                  enabled: false,
                  child: AvisosFlutuantes(margem: 16, child: tela),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Distância entre as linhas de botões que quebram. No celular a área de toque
/// de cada botão já afasta uma linha da outra; com mouse ela não existe.
double espacoEntreLinhas(BuildContext context) =>
    Theme.of(context).materialTapTargetSize == MaterialTapTargetSize.shrinkWrap
    ? 8
    : 0;
