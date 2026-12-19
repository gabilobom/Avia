import 'package:material_ui/material_ui.dart';

/// Os raios de canto do app. Antes cada tela escolhia um número: havia 4, 5,
/// 12, 16 e 24 convivendo, às vezes dois valores para a mesma coisa.
const raioGrande = 24.0;
const raioCartao = 16.0;
const raioPequeno = 12.0;
const raioBarra = 4.0;

const marromEscuro = Color(0xFF5F2D15);
const ouro = Color(0xFFEFA831);
const _creme = Color(0xFFFCF2E5);

const _claro = ColorScheme(
  brightness: Brightness.light,
  primary: marromEscuro,
  onPrimary: Color(0xFFFCF4E6),
  secondary: marromEscuro,
  onSecondary: Color(0xFFFCF4E6),
  secondaryContainer: Color(0xFFF0DAC2),
  onSecondaryContainer: Color(0xFF4F2611),
  tertiary: Color(0xFFD16022),
  onTertiary: Color(0xFFFCF8F1),
  error: Color(0xFFCC2A1B),
  onError: Color(0xFFFCF8F1),
  surface: _creme,
  onSurface: Color(0xFF3E1B0B),
  onSurfaceVariant: Color(0xFF5C4033),
  surfaceContainerLow: Color(0xFFFEF9F1),
  surfaceContainer: Color(0xFFFEF9F1),
  surfaceContainerHigh: Color(0xFFFEF9F1),
  surfaceContainerHighest: Color(0xFFF1E2CF),
  outline: Color(0xFFB99A83),
  outlineVariant: Color(0xFFE3CDB5),
);

const _escuro = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFFCF2E5),
  onPrimary: marromEscuro,
  secondary: Color(0xFFFCF2E5),
  onSecondary: marromEscuro,
  secondaryContainer: Color(0xFF4F2A17),
  onSecondaryContainer: Color(0xFFF6E3CD),
  tertiary: Color(0xFFE8762F),
  onTertiary: Color(0xFF241109),
  error: Color(0xFFFF8A75),
  onError: Color(0xFF3E1B0B),
  surface: Color(0xFF241109),
  onSurface: Color(0xFFFCF2E5),
  onSurfaceVariant: Color(0xFFE6D3C1),
  surfaceContainerLow: Color(0xFF331A0E),
  surfaceContainer: Color(0xFF331A0E),
  surfaceContainerHigh: Color(0xFF3B2012),
  surfaceContainerHighest: Color(0xFF452616),
  outline: Color(0xFF8C6650),
  outlineVariant: Color(0xFF573421),
);

/// O par de cores de "atenção": o que não é erro, mas pede o olho — uma
/// conta que vence em breve, um orçamento perto do limite. Vive no tema para
/// seguir a cor que a pessoa escolheu em Aparência, em vez de ficar marrom e
/// dourado em qualquer paleta.
class CoresDeAtencao extends ThemeExtension<CoresDeAtencao> {
  const CoresDeAtencao({required this.fundo, required this.letra});

  final Color fundo;
  final Color letra;

  @override
  CoresDeAtencao copyWith({Color? fundo, Color? letra}) =>
      CoresDeAtencao(fundo: fundo ?? this.fundo, letra: letra ?? this.letra);

  @override
  CoresDeAtencao lerp(CoresDeAtencao? outro, double t) => outro == null
      ? this
      : CoresDeAtencao(
          fundo: Color.lerp(fundo, outro.fundo, t)!,
          letra: Color.lerp(letra, outro.letra, t)!,
        );
}

/// As cores de atenção do tema em uso, com a paleta da Avia como reserva.
CoresDeAtencao atencaoDe(ThemeData tema) =>
    tema.extension<CoresDeAtencao>() ??
    const CoresDeAtencao(fundo: ouro, letra: marromEscuro);

TextStyle? _destaque(TextStyle? base, {double? tamanho}) => base?.copyWith(
  fontFamily: 'Baloo2',
  fontSize: tamanho,
  fontWeight: FontWeight.w800,
  fontVariations: const [FontVariation.weight(800)],
);

TextStyle? _peso(TextStyle? base, double peso, {double? tamanho}) =>
    base?.copyWith(
      fontSize: tamanho,
      fontWeight: FontWeight.values[((peso / 100).round() - 1).clamp(0, 8)],
      fontVariations: [FontVariation.weight(peso)],
    );

ThemeData temaAvia(Brightness brilho, [Color? semente]) {
  final cores = semente != null
      ? ColorScheme.fromSeed(seedColor: semente, brightness: brilho)
      : brilho == Brightness.light
      ? _claro
      : _escuro;
  final base = ThemeData(colorScheme: cores, fontFamily: 'Nunito');
  final textos = base.textTheme.copyWith(
    headlineMedium: _destaque(base.textTheme.headlineMedium),
    headlineSmall: _destaque(base.textTheme.headlineSmall),
    titleLarge: _destaque(base.textTheme.titleLarge),
    titleMedium: _peso(base.textTheme.titleMedium, 700),
    titleSmall: _peso(base.textTheme.titleSmall, 700),
    bodyLarge: _peso(base.textTheme.bodyLarge, 600),
    bodyMedium: _peso(base.textTheme.bodyMedium, 600),
    bodySmall: _peso(base.textTheme.bodySmall, 600, tamanho: 13),
    labelLarge: _peso(base.textTheme.labelLarge, 700),
    labelMedium: _peso(base.textTheme.labelMedium, 700, tamanho: 12.5),
    labelSmall: _peso(base.textTheme.labelSmall, 700, tamanho: 12),
  );
  OutlineInputBorder borda(Color cor, [double largura = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(raioGrande),
        borderSide: BorderSide(color: cor, width: largura),
      );

  return base.copyWith(
    textTheme: textos,
    extensions: [
      // Na paleta da Avia, o ouro da marca; em qualquer outra, o tom de
      // destaque daquela paleta.
      semente == null
          ? const CoresDeAtencao(fundo: ouro, letra: marromEscuro)
          : CoresDeAtencao(fundo: cores.tertiary, letra: cores.onTertiary),
    ],
    scaffoldBackgroundColor: cores.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: cores.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: _destaque(
        textos.headlineSmall,
        tamanho: 28,
      )?.copyWith(color: cores.onSurface),
    ),
    cardTheme: CardThemeData(
      color: cores.surfaceContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(raioCartao),
        side: BorderSide(color: cores.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: cores.surfaceContainer,
      border: borda(cores.outlineVariant),
      enabledBorder: borda(cores.outlineVariant),
      focusedBorder: borda(cores.tertiary, 2),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: cores.tertiary,
      foregroundColor: cores.onTertiary,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cores.surfaceContainer,
      indicatorColor: cores.primary,
      iconTheme: WidgetStateProperty.resolveWith(
        (estados) => IconThemeData(
          color: estados.contains(WidgetState.selected)
              ? cores.onPrimary
              : cores.onSurfaceVariant,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      indicatorColor: cores.primary,
      selectedIconTheme: IconThemeData(color: cores.onPrimary),
      unselectedIconTheme: IconThemeData(color: cores.onSurfaceVariant),
      selectedLabelTextStyle: textos.labelLarge?.copyWith(
        color: cores.onSurface,
      ),
      unselectedLabelTextStyle: textos.labelLarge?.copyWith(
        color: cores.onSurfaceVariant,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: cores.secondaryContainer,
      selectedColor: cores.primary,
      showCheckmark: false,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: textos.labelLarge?.copyWith(
        color: WidgetStateColor.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? cores.onPrimary
              : cores.onSecondaryContainer,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? cores.primary
              : cores.secondaryContainer,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? cores.onPrimary
              : cores.onSecondaryContainer,
        ),
      ),
    ),
  );
}
