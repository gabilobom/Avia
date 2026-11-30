import 'package:avia/dominio/busca_de_codigo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final hoje = DateTime(2007, 12, 1);
  const barras = '00193373700000001000500940144816060680935031';

  test('acha a linha digitável no meio do texto de um PDF', () {
    final achados = encontrarCodigos('''
Banco do Brasil | 001-9 | 00190.50095 40144.816069 06809.350314 3 37370000000100
Vencimento 31/12/2007   CNPJ 00.000.000/0001-91
Nosso número 123456789
Conta de consumo
846700000017 435900240209 024050002435 842210108119
00190.50095 40144.816069 06809.350314 3 37370000000100
''', hoje);

    expect(achados, hasLength(2));
    expect(achados.first.codigoBarras, barras);
    expect(achados.last.valorCentavos, 14359);
  });

  test('não inventa código em texto comum', () {
    expect(
      encontrarCodigos('Telefone (85) 99999-0000, total R\$ 10,00', hoje),
      isEmpty,
    );
  });
}
