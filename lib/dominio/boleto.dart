import '../core/datas.dart';
import 'codigo.dart';

class CodigoBoleto {
  const CodigoBoleto({
    required this.codigoBarras,
    required this.linhaDigitavel,
    this.valorCentavos,
    this.vencimento,
  });

  final String codigoBarras;
  final String linhaDigitavel;
  final int? valorCentavos;
  final DateTime? vencimento;
}

CodigoBoleto? lerCodigoBoleto(String texto, DateTime hoje) {
  final digitos = apenasDigitos(texto);
  return switch (digitos.length) {
    44 =>
      digitos.startsWith('8')
          ? _arrecadacao(digitos)
          : _bancario(digitos, hoje),
    47 => _bancarioPelaLinha(digitos, hoje),
    48 => _arrecadacaoPelaLinha(digitos),
    _ => null,
  };
}

int _digito(String numero, int posicao) => numero.codeUnitAt(posicao) - 48;

int _somaPonderada(String numero, int Function(int indice) peso) {
  var soma = 0;
  for (var i = 0; i < numero.length; i++) {
    soma += _digito(numero, numero.length - 1 - i) * peso(i);
  }
  return soma;
}

int modulo10(String numero) {
  var soma = 0;
  for (var i = 0; i < numero.length; i++) {
    final produto = _digito(numero, numero.length - 1 - i) * (i.isEven ? 2 : 1);
    soma += produto ~/ 10 + produto % 10;
  }
  return (10 - soma % 10) % 10;
}

int modulo11Bancario(String numero) {
  final digito = 11 - _somaPonderada(numero, (i) => 2 + i % 8) % 11;
  return digito == 0 || digito >= 10 ? 1 : digito;
}

int modulo11Arrecadacao(String numero) {
  final resto = _somaPonderada(numero, (i) => 2 + i % 8) % 11;
  if (resto < 2) return 0;
  return resto == 10 ? 1 : 11 - resto;
}

CodigoBoleto? _bancarioPelaLinha(String linha, DateTime hoje) {
  final campos = [
    linha.substring(0, 10),
    linha.substring(10, 21),
    linha.substring(21, 32),
  ];
  for (final campo in campos) {
    final base = campo.substring(0, campo.length - 1);
    if (modulo10(base) != _digito(campo, campo.length - 1)) return null;
  }
  final barras =
      linha.substring(0, 4) +
      linha.substring(32, 47) +
      linha.substring(4, 9) +
      linha.substring(10, 20) +
      linha.substring(21, 31);
  return _bancario(barras, hoje);
}

CodigoBoleto? _bancario(String barras, DateTime hoje) {
  final semDigito = barras.substring(0, 4) + barras.substring(5);
  if (modulo11Bancario(semDigito) != _digito(barras, 4)) return null;

  String comDigito(String campo) => '$campo${modulo10(campo)}';
  final linha =
      comDigito(barras.substring(0, 4) + barras.substring(19, 24)) +
      comDigito(barras.substring(24, 34)) +
      comDigito(barras.substring(34, 44)) +
      barras.substring(4, 19);
  final valor = int.parse(barras.substring(9, 19));

  return CodigoBoleto(
    codigoBarras: barras,
    linhaDigitavel: linha,
    valorCentavos: valor == 0 ? null : valor,
    vencimento: vencimentoDoFator(int.parse(barras.substring(5, 9)), hoje),
  );
}

DateTime? vencimentoDoFator(int fator, DateTime hoje) {
  if (fator < 1000) return null;
  final antigo = DateTime(1997, 10, 7 + fator);
  final novo = DateTime(2025, 2, 22 + fator - 1000);
  Duration distancia(DateTime data) => data.difference(somenteDia(hoje)).abs();
  return distancia(novo) <= distancia(antigo) ? novo : antigo;
}

int Function(String)? _moduloDaArrecadacao(String inicio) =>
    switch (inicio[2]) {
      '6' || '7' => modulo10,
      '8' || '9' => modulo11Arrecadacao,
      _ => null,
    };

CodigoBoleto? _arrecadacaoPelaLinha(String linha) {
  if (!linha.startsWith('8')) return null;
  final modulo = _moduloDaArrecadacao(linha);
  if (modulo == null) return null;
  final barras = StringBuffer();
  for (var inicio = 0; inicio < 48; inicio += 12) {
    final bloco = linha.substring(inicio, inicio + 11);
    if (modulo(bloco) != _digito(linha, inicio + 11)) return null;
    barras.write(bloco);
  }
  return _arrecadacao(barras.toString());
}

CodigoBoleto? _arrecadacao(String barras) {
  final modulo = _moduloDaArrecadacao(barras);
  if (modulo == null) return null;
  final semDigito = barras.substring(0, 3) + barras.substring(4);
  if (modulo(semDigito) != _digito(barras, 3)) return null;

  final linha = StringBuffer();
  for (var inicio = 0; inicio < 44; inicio += 11) {
    final bloco = barras.substring(inicio, inicio + 11);
    linha.write('$bloco${modulo(bloco)}');
  }
  final temValor = barras[2] == '6' || barras[2] == '8';
  final valor = temValor ? int.parse(barras.substring(4, 15)) : 0;

  return CodigoBoleto(
    codigoBarras: barras,
    linhaDigitavel: linha.toString(),
    valorCentavos: valor == 0 ? null : valor,
  );
}
