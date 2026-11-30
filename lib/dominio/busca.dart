import '../core/dinheiro.dart';

const _acentos = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'é': 'e',
  'ê': 'e',
  'í': 'i',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ü': 'u',
  'ç': 'c',
};

String normalizar(String texto) => texto
    .toLowerCase()
    .split('')
    .map((letra) => _acentos[letra] ?? letra)
    .join()
    .trim();

bool combina(String termo, {required List<String?> textos, int? valor}) {
  final procurado = normalizar(termo);
  if (procurado.isEmpty) return true;
  if (textos.any((t) => t != null && normalizar(t).contains(procurado))) {
    return true;
  }
  if (valor == null || !RegExp(r'^[\d.,]+$').hasMatch(procurado)) return false;
  final digitos = procurado.replaceAll(RegExp(r'\D'), '');
  return digitos.isNotEmpty &&
      centavosParaCampo(valor).replaceAll(RegExp(r'\D'), '').contains(digitos);
}
