import 'package:avia/dominio/faturas.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final hoje = DateTime(2026, 12, 29);
  List<PeriodoDeFaturas> periodos(
    Map<(int, String), int> valores, {
    bool porAno = false,
    int quantos = 12,
  }) => faturasPorPeriodo(
    cartoes: {1, 2},
    valores: valores,
    hoje: hoje,
    porAno: porAno,
    quantos: quantos,
  );

  test('soma por mês, separa por cartão e não deixa buraco', () {
    final p = periodos({
      (1, '2026-10'): 1000,
      (2, '2026-10'): 500,
      (1, '2026-12'): 700,
      (3, '2026-11'): 9999,
    });
    expect(p.map((p) => p.total), [1500, 0, 700]);
    expect(p.first.porCartao, {1: 1000, 2: 500});
    expect(p.last.inicio, DateTime(2026, 12));
  });

  test('mostra só três meses à frente e o mês de hoje sempre entra', () {
    final p = periodos({
      (1, '2025-01'): 100,
      for (var m = 1; m <= 9; m++) (1, '2027-0$m'): 100,
    });
    expect(p, hasLength(12));
    expect(p.last.inicio, DateTime(2027, 3));
    expect(p.map((p) => p.inicio), contains(DateTime(2026, 12)));
  });

  test('por ano soma os meses; sem fatura não há período', () {
    final p = periodos({
      (1, '2025-03'): 100,
      (1, '2026-01'): 200,
      (2, '2026-02'): 300,
    }, porAno: true);
    expect(p.map((p) => p.total), [100, 500]);
    expect(periodos({}), isEmpty);
    expect(periodos({(3, '2026-12'): 100}), isEmpty);
  });
}
