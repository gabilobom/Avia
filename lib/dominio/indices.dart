import 'dart:math' as math;

import '../dados/banco.dart';

/// Séries públicas do Banco Central (SGS) usadas para estimar rendimento.
enum SerieDoBc {
  /// CDI, % ao dia útil.
  cdi(12, 'CDI'),

  /// Selic, % ao dia útil.
  selic(11, 'Selic'),

  /// IPCA, % ao mês, com a data no dia 1º do mês.
  ipca(433, 'IPCA');

  const SerieDoBc(this.codigo, this.rotulo);
  final int codigo;
  final String rotulo;
}

typedef Indices = Map<SerieDoBc, SerieDeTaxas>;

int diasEntre(DateTime de, DateTime ate) => DateTime.utc(
  ate.year,
  ate.month,
  ate.day,
).difference(DateTime.utc(de.year, de.month, de.day)).inDays;

class SerieDeTaxas {
  SerieDeTaxas({required this.desde, required Map<DateTime, double> taxas})
    : taxas = Map.fromEntries(
        taxas.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      );

  /// A partir de quando a série foi buscada. Antes disso não há como estimar.
  final DateTime desde;

  /// Dia (ou mês) e a taxa em %, em ordem de data.
  final Map<DateTime, double> taxas;

  DateTime? get ultimoDia => taxas.isEmpty ? null : taxas.keys.last;

  /// A última taxa diária levada a um ano de 252 dias úteis, em fração.
  double? get anual => taxas.isEmpty
      ? null
      : math.pow(1 + taxas.values.last / 100, 252).toDouble() - 1;
}

SerieDoBc? serieDoIndexador(Indexador indexador) => switch (indexador) {
  Indexador.cdi => SerieDoBc.cdi,
  Indexador.selic => SerieDoBc.selic,
  Indexador.ipca => SerieDoBc.ipca,
  Indexador.prefixado || Indexador.variavel => null,
};

/// Quando o dinheiro para de render. No cofrinho a data é uma meta ou o fim da
/// promoção: ele continua rendendo até ser resgatado.
DateTime? fimDoRendimento(Investimento investimento) =>
    investimento.tipo == TipoDeInvestimento.cofrinho
    ? null
    : investimento.vencimento;

/// Quanto [valor] rende num dia útil pela última taxa publicada. Nulo quando
/// não dá para saber: IPCA, rendimento variável, sem taxa ou sem índice.
int? rendimentoPorDiaUtil(
  Investimento investimento,
  Indices indices,
  int valor,
) {
  final taxa = investimento.taxa;
  if (taxa == null) return null;
  final fracao = taxa / 10000;
  final diaria = switch (investimento.indexador) {
    Indexador.prefixado => math.pow(1 + fracao, 1 / 252) - 1,
    Indexador.cdi || Indexador.selic => switch (indices[serieDoIndexador(
          investimento.indexador,
        )]
        ?.taxas
        .values
        .lastOrNull) {
      final double ultima => ultima / 100 * fracao,
      null => null,
    },
    Indexador.ipca || Indexador.variavel => null,
  };
  return diaria == null ? null : (valor * diaria).round();
}

/// Por quanto multiplicar um valor aplicado em [de] para saber quanto vale em
/// [ate]. Nulo quando não dá para estimar: sem taxa contratada, rendimento
/// variável ou índice que ainda não foi baixado. Para de render no vencimento.
double? fatorDeRendimento(
  Investimento investimento,
  Indices indices,
  DateTime de,
  DateTime ate,
) {
  final taxa = investimento.taxa;
  if (taxa == null || investimento.indexador == Indexador.variavel) return null;
  final vence = fimDoRendimento(investimento);
  final fim = vence != null && vence.isBefore(ate) ? vence : ate;
  final serie = indices[serieDoIndexador(investimento.indexador)];
  if (investimento.indexador != Indexador.prefixado &&
      (serie == null || serie.taxas.isEmpty || de.isBefore(serie.desde))) {
    return null;
  }
  if (!fim.isAfter(de)) return 1;
  final fracao = taxa / 10000;
  double aoAno() => math.pow(1 + fracao, diasEntre(de, fim) / 365).toDouble();

  switch (investimento.indexador) {
    case Indexador.prefixado:
      return aoAno();
    case Indexador.cdi || Indexador.selic:
      // A taxa de um dia útil rende daquele dia para o seguinte: a do próprio
      // dia do resgate não conta.
      var fator = 1.0;
      for (final MapEntry(key: dia, value: diaria) in serie!.taxas.entries) {
        if (dia.isBefore(de)) continue;
        if (!dia.isBefore(fim)) break;
        fator *= 1 + diaria / 100 * fracao;
      }
      return fator;
    case Indexador.ipca:
      // Mês incompleto entra na proporção dos dias. Mês ainda não publicado
      // fica sem inflação: só a taxa fixa rende até o índice sair.
      var fator = aoAno();
      for (final MapEntry(key: mes, value: mensal) in serie!.taxas.entries) {
        final proximo = DateTime(mes.year, mes.month + 1);
        final inicio = de.isAfter(mes) ? de : mes;
        final termino = fim.isBefore(proximo) ? fim : proximo;
        final dias = diasEntre(inicio, termino);
        if (dias <= 0) continue;
        fator *= math.pow(1 + mensal / 100, dias / diasEntre(mes, proximo));
      }
      return fator;
    case Indexador.variavel:
      return null;
  }
}
