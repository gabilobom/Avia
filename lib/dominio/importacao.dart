import 'boleto.dart';

String descricaoDoArquivo(String? nome) {
  final limpo = (nome ?? '')
      .replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')
      .replaceAll(RegExp(r'[_\-]+'), ' ')
      .trim();
  if (limpo.isEmpty) return 'Boleto';
  return limpo.length > 120 ? limpo.substring(0, 120) : limpo;
}

bool jaCadastrado(CodigoBoleto codigo, Iterable<String?> codigosSalvos) =>
    codigosSalvos.any(
      (salvo) => salvo == codigo.codigoBarras || salvo == codigo.linhaDigitavel,
    );
