import 'boleto.dart';

final _sequencia = RegExp(r'\d(?:[\d .\-]{0,3}\d){10,}');

List<CodigoBoleto> encontrarCodigos(String texto, DateTime hoje) {
  final achados = <String, CodigoBoleto>{};
  for (final linha in texto.split(RegExp(r'[\r\n]+'))) {
    for (final trecho in _sequencia.allMatches(linha)) {
      final digitos = trecho[0]!.replaceAll(RegExp(r'\D'), '');
      for (final tamanho in const [47, 48, 44]) {
        for (var i = 0; i + tamanho <= digitos.length; i++) {
          final lido = lerCodigoBoleto(digitos.substring(i, i + tamanho), hoje);
          if (lido != null) {
            achados.putIfAbsent(lido.codigoBarras, () => lido);
          }
        }
      }
    }
  }
  return achados.values.toList();
}
