import 'package:material_ui/material_ui.dart';

import '../../dados/banco.dart';

const coresDisponiveis = [
  Color(0xFFD16022),
  Color(0xFFEFA831),
  Color(0xFF8C4A2F),
  Color(0xFF4F8A6B),
  Color(0xFF2E9C9C),
  Color(0xFF3F6E9A),
  Color(0xFF5B5FC7),
  Color(0xFF9B5DA6),
  Color(0xFFC94F7C),
  Color(0xFF7A7A7A),
  Color(0xFFC62828),
  Color(0xFFF57C00),
  Color(0xFFFBC02D),
  Color(0xFF7CB342),
  Color(0xFF2E7D32),
  Color(0xFF00897B),
  Color(0xFF29B6F6),
  Color(0xFF1A237E),
  Color(0xFFEC407A),
  Color(0xFF37474F),
];

Color? corDe(int? valor) => valor == null ? null : Color(valor);

/// A cor escolhida ou, sem escolha, uma da paleta tirada do id: assim os
/// investimentos já nascem diferentes e cada um mantém a sua.
Color corDoInvestimento(Investimento investimento) =>
    corDe(investimento.cor) ??
    coresDisponiveis[investimento.id % coresDisponiveis.length];

/// Igual a [corDoInvestimento], para os cartões não ficarem todos iguais.
Color corDoCartao(CartaoDeCredito cartao) =>
    corDe(cartao.cor) ?? coresDisponiveis[cartao.id % coresDisponiveis.length];

/// Letra legível sobre um fundo colorido.
Color corDoTextoSobre(Color fundo) =>
    fundo.computeLuminance() > 0.45 ? Colors.black87 : Colors.white;

class SeletorDeCor extends StatelessWidget {
  const SeletorDeCor({super.key, required this.cor, required this.aoMudar});

  final int? cor;
  final ValueChanged<int?> aoMudar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    Widget bolinha(Color? opcao, String rotulo) {
      final valor = opcao?.toARGB32();
      final marcada = valor == cor;
      return Semantics(
        button: true,
        selected: marcada,
        label: rotulo,
        child: InkResponse(
          onTap: () => aoMudar(valor),
          radius: 24,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: opcao ?? tema.colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
              border: Border.all(
                color: marcada
                    ? tema.colorScheme.onSurface
                    : tema.colorScheme.outlineVariant,
                width: marcada ? 3 : 1,
              ),
            ),
            child: opcao == null
                ? Icon(Icons.block, color: tema.colorScheme.onSurfaceVariant)
                : marcada
                ? const Icon(Icons.check, color: Colors.white)
                : null,
          ),
        ),
      );
    }

    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Cor'),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          bolinha(null, 'Sem cor'),
          for (final (i, opcao) in coresDisponiveis.indexed)
            bolinha(opcao, 'Cor ${i + 1}'),
        ],
      ),
    );
  }
}
