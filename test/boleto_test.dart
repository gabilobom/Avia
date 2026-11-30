import 'package:avia/dominio/boleto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final em2007 = DateTime(2007, 12, 1);
  const linhaBanco = '00190.50095 40144.816069 06809.350314 3 37370000000100';
  const barrasBanco = '00193373700000001000500940144816060680935031';
  const linhaConsumo = '846700000017 435900240209 024050002435 842210108119';

  String trocarUltimo(String texto) {
    final ultimo = int.parse(texto[texto.length - 1]);
    return '${texto.substring(0, texto.length - 1)}${(ultimo + 1) % 10}';
  }

  test('lê a linha digitável de um boleto bancário', () {
    final lido = lerCodigoBoleto(linhaBanco, em2007)!;

    expect(lido.codigoBarras, barrasBanco);
    expect(lido.valorCentavos, 100);
    expect(lido.vencimento, DateTime(2007, 12, 31));
  });

  test('converte o código de barras bancário de volta para a linha', () {
    final lido = lerCodigoBoleto(barrasBanco, em2007)!;

    expect(lido.linhaDigitavel, linhaBanco.replaceAll(RegExp(r'\D'), ''));
  });

  test('lê uma conta de consumo nos dois formatos', () {
    final pelaLinha = lerCodigoBoleto(linhaConsumo, em2007)!;
    final pelasBarras = lerCodigoBoleto(pelaLinha.codigoBarras, em2007)!;

    expect(pelaLinha.codigoBarras, hasLength(44));
    expect(pelaLinha.valorCentavos, 14359);
    expect(pelaLinha.vencimento, isNull);
    expect(pelasBarras.linhaDigitavel, pelaLinha.linhaDigitavel);
  });

  test('recusa dígito verificador errado', () {
    final linha = linhaBanco.replaceAll(RegExp(r'\D'), '');
    final primeiroCampo = linha.replaceRange(9, 10, '6');

    expect(lerCodigoBoleto(primeiroCampo, em2007), isNull);
    expect(lerCodigoBoleto(trocarUltimo(linha), em2007), isNull);
    expect(lerCodigoBoleto(trocarUltimo(barrasBanco), em2007), isNull);
    expect(lerCodigoBoleto(trocarUltimo(linhaConsumo), em2007), isNull);
    expect(lerCodigoBoleto('123', em2007), isNull);
  });

  test('trata o reinício do fator de vencimento', () {
    expect(
      vencimentoDoFator(9999, DateTime(2025, 2, 1)),
      DateTime(2025, 2, 21),
    );
    expect(
      vencimentoDoFator(1000, DateTime(2025, 3, 1)),
      DateTime(2025, 2, 22),
    );
    expect(
      vencimentoDoFator(1646, DateTime(2026, 11, 30)),
      DateTime(2026, 11, 30),
    );
    expect(vencimentoDoFator(0, DateTime(2026)), isNull);
  });
}
