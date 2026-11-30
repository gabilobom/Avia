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

String textoDoHtml(String html) => html
    .replaceAll(
      RegExp(r'<(script|style)[^>]*>[\s\S]*?</\1>', caseSensitive: false),
      ' ',
    )
    .replaceAll(
      RegExp(r'<br\s*/?>|</(p|div|tr|td|li|h\d)>', caseSensitive: false),
      '\n',
    )
    .replaceAll(RegExp(r'<[^>]+>'), ' ')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');
