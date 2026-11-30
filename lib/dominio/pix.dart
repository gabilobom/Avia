const _semAcento = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};

String textoParaPix(String texto, int maximo) {
  final limpo = texto
      .trim()
      .split('')
      .map((letra) {
        final troca = _semAcento[letra.toLowerCase()];
        if (troca == null) return letra;
        return letra == letra.toLowerCase() ? troca : troca.toUpperCase();
      })
      .join()
      .replaceAll(RegExp(r'[^A-Za-z0-9 ]'), '')
      .toUpperCase();
  return limpo.length > maximo ? limpo.substring(0, maximo).trim() : limpo;
}

String chaveNoFormatoPix(String tipo, String chave) {
  final texto = chave.trim();
  String digitos() => texto.replaceAll(RegExp(r'\D'), '');
  switch (tipo) {
    case 'CPF' || 'CNPJ':
      return digitos();
    case 'Telefone':
      final numero = digitos();
      return texto.startsWith('+') || numero.length > 11
          ? '+$numero'
          : '+55$numero';
    case 'E-mail':
      return texto.toLowerCase();
    default:
      return texto;
  }
}

String _campo(String id, String valor) =>
    '$id${valor.length.toString().padLeft(2, '0')}$valor';

String crc16(String texto) {
  var crc = 0xFFFF;
  for (final unidade in texto.codeUnits) {
    crc ^= unidade << 8;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x8000) != 0 ? (crc << 1) ^ 0x1021 : crc << 1;
      crc &= 0xFFFF;
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}

String? pixCopiaECola({
  required String tipo,
  required String chave,
  required String titular,
  required String cidade,
  required int centavos,
}) {
  final destino = chaveNoFormatoPix(tipo, chave);
  final nome = textoParaPix(titular, 25);
  final local = textoParaPix(cidade, 15);
  final conta = _campo('00', 'br.gov.bcb.pix') + _campo('01', destino);
  if (destino.isEmpty ||
      nome.isEmpty ||
      local.isEmpty ||
      conta.length > 99 ||
      centavos <= 0) {
    return null;
  }
  final valor =
      '${centavos ~/ 100}.${(centavos % 100).toString().padLeft(2, '0')}';
  final corpo = [
    _campo('00', '01'),
    _campo('26', conta),
    _campo('52', '0000'),
    _campo('53', '986'),
    _campo('54', valor),
    _campo('58', 'BR'),
    _campo('59', nome),
    _campo('60', local),
    _campo('62', _campo('05', '***')),
    '6304',
  ].join();
  return '$corpo${crc16(corpo)}';
}

bool ehPixCopiaECola(String texto) => texto.trim().startsWith('000201');

Map<String, String> _lerCampos(String texto) {
  final campos = <String, String>{};
  var i = 0;
  while (i + 4 <= texto.length) {
    final tamanho = int.tryParse(texto.substring(i + 2, i + 4));
    if (tamanho == null || i + 4 + tamanho > texto.length) break;
    campos[texto.substring(i, i + 2)] = texto.substring(i + 4, i + 4 + tamanho);
    i += 4 + tamanho;
  }
  return campos;
}

int? valorDoPixCopiaECola(String texto) {
  if (!ehPixCopiaECola(texto)) return null;
  final valor = double.tryParse(_lerCampos(texto.trim())['54'] ?? '');
  return valor == null ? null : (valor * 100).round();
}

String? validarPixDePagamento(String texto) {
  final limpo = texto.trim();
  if (limpo.isEmpty) return null;
  if (ehPixCopiaECola(limpo)) {
    final semCrc = limpo.length > 4 ? limpo.substring(0, limpo.length - 4) : '';
    return semCrc.endsWith('6304') &&
            crc16(semCrc) == limpo.substring(limpo.length - 4).toUpperCase()
        ? null
        : 'Pix copia e cola incompleto. Copie de novo.';
  }
  if (limpo.contains(RegExp(r'\s')) || limpo.length > 77) {
    return 'Chave Pix inválida';
  }
  return null;
}

List<String> encontrarPix(String texto) {
  final achados = <String>{};
  for (final fonte in [texto, texto.replaceAll(RegExp(r'[\r\n]+'), '')]) {
    for (final inicio in RegExp('000201').allMatches(fonte)) {
      final limite = inicio.start + 700;
      var busca = inicio.start;
      while (true) {
        final crc = fonte.indexOf('6304', busca);
        if (crc < 0 || crc + 8 > fonte.length || crc + 8 > limite) break;
        final candidato = fonte.substring(inicio.start, crc + 8);
        if (validarPixDePagamento(candidato) == null) {
          achados.add(candidato);
          break;
        }
        busca = crc + 1;
      }
    }
  }
  return achados.toList();
}
