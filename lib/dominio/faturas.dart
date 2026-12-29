import '../core/datas.dart';
import 'modelos.dart';

/// Quanto cada cartão somou num mês ou ano.
class PeriodoDeFaturas {
  const PeriodoDeFaturas({required this.inicio, required this.porCartao});

  /// Primeiro dia do mês ou do ano.
  final DateTime inicio;

  /// Só os cartões com alguma fatura no período.
  final Map<int, int> porCartao;

  int get total => porCartao.values.fold(0, (soma, valor) => soma + valor);
}

/// Total da fatura de cada cartão em cada competência. Vale o da conta a pagar,
/// que já respeita o total digitado; cartão de outra pessoa não vira conta, e aí
/// vale a soma das parcelas.
Map<(int, String), int> valoresDasFaturas({
  required List<ParcelaDaCompra> parcelas,
  required List<BoletoDetalhado> boletos,
}) {
  final valores = <(int, String), int>{};
  for (final item in parcelas) {
    if (item.compra.cartaoId case final cartao?) {
      valores.update(
        (cartao, item.parcela.competencia),
        (soma) => soma + item.parcela.valor,
        ifAbsent: () => item.parcela.valor,
      );
    }
  }
  for (final item in boletos) {
    final boleto = item.boleto;
    if ((boleto.cartaoId, boleto.competencia, boleto.valorCentavos) case (
      final cartao?,
      final competencia?,
      final valor?,
    )) {
      valores[(cartao, competencia)] = valor;
    }
  }
  return valores;
}

/// Quantos meses à frente entram no gráfico, com o que já foi parcelado.
const mesesAFrente = 3;

/// As faturas dos [cartoes] mês a mês ou ano a ano, do mais antigo para o mais
/// novo, sem buracos. Vazio quando não há fatura nenhuma.
List<PeriodoDeFaturas> faturasPorPeriodo({
  required Set<int> cartoes,
  required Map<(int, String), int> valores,
  required DateTime hoje,
  required bool porAno,
  required int quantos,
}) {
  DateTime comeco(DateTime data) =>
      porAno ? DateTime(data.year) : DateTime(data.year, data.month);
  // Uma assinatura já lançada por anos não pode empurrar o hoje para fora.
  final limite = competenciaDe(DateTime(hoje.year, hoje.month + mesesAFrente));
  final somas = <DateTime, Map<int, int>>{};
  for (final MapEntry(key: (cartao, competencia), value: valor)
      in valores.entries) {
    if (valor == 0 || !cartoes.contains(cartao)) continue;
    if (competencia.compareTo(limite) > 0) continue;
    final mes = somas.putIfAbsent(
      comeco(DateTime.parse('$competencia-01')),
      () => {},
    );
    mes.update(cartao, (soma) => soma + valor, ifAbsent: () => valor);
  }
  if (somas.isEmpty) return const [];
  final atual = comeco(hoje);
  final datas = [...somas.keys, atual]..sort();
  final periodos = <PeriodoDeFaturas>[];
  for (
    var data = datas.first;
    !data.isAfter(datas.last);
    data = porAno
        ? DateTime(data.year + 1)
        : DateTime(data.year, data.month + 1)
  ) {
    periodos.add(
      PeriodoDeFaturas(inicio: data, porCartao: somas[data] ?? const {}),
    );
  }
  return periodos.length <= quantos
      ? periodos
      : periodos.sublist(periodos.length - quantos);
}
