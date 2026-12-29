import 'estratificacao.dart';
import 'modelos.dart';

/// O que as compras já lançadas num cartão vão cobrar nas faturas que ainda
/// não chegaram. Serve para responder "quanto do meu cartão já está gasto
/// antes de eu comprar mais", que a fatura do mês sozinha não mostra.
class Comprometido {
  const Comprometido({
    required this.total,
    required this.meses,
    required this.minhaParte,
  });

  /// Soma das parcelas das competências depois da atual.
  final int total;

  /// Quantas faturas futuras têm alguma parcela.
  final int meses;

  /// O total menos o que vai ser cobrado de outras pessoas.
  final int minhaParte;

  bool get vazio => total == 0;
}

/// [atual] é a competência AAAA-MM de hoje: ela já é a fatura do mês e não
/// conta como compromisso futuro. Compra mensal só conta pelas parcelas já
/// geradas, porque não dá para saber até quando a assinatura vai durar.
Comprometido comprometidoNoCartao({
  required List<ParcelaDoCartao> parcelas,
  required String atual,
  List<CobrancaDetalhada> cobrancas = const [],
}) {
  final cobradoPorParcela = <int, int>{};
  for (final item in cobrancas) {
    cobradoPorParcela.update(
      item.parcela.id,
      (soma) => soma + item.cobranca.valor,
      ifAbsent: () => item.cobranca.valor,
    );
  }
  var total = 0;
  var cobrado = 0;
  final competencias = <String>{};
  for (final item in parcelas) {
    if (item.parcela.competencia.compareTo(atual) <= 0) continue;
    total += item.parcela.valor;
    cobrado += cobradoPorParcela[item.parcela.id] ?? 0;
    competencias.add(item.parcela.competencia);
  }
  return Comprometido(
    total: total,
    meses: competencias.length,
    minhaParte: total - cobrado,
  );
}

/// Quanto do limite do cartão já está tomado: todas as parcelas lançadas cuja
/// fatura ainda não foi paga, inclusive as dos meses que vêm. Fatura paga
/// devolve o limite; é assim que o banco conta.
class LimiteDoCartao {
  const LimiteDoCartao({required this.limite, required this.usado});

  final int limite;
  final int usado;

  int get disponivel => limite - usado;

  bool get estourou => usado > limite;

  double get proporcao => limite == 0 ? 0 : usado / limite;
}

/// [atual] é a competência (AAAA-MM) de hoje e [competenciasPagas] são as
/// competências cuja fatura já foi paga.
///
/// Parcela de mês que já passou só pesa se a fatura dela existe e continua em
/// aberto ([competenciasEmAberto], atrasada). Sem fatura nenhuma — compra
/// lançada tarde, de um mês anterior ao cartão no app — não há o que dizer que
/// está em aberto, e contá-la encolheria o limite para sempre.
LimiteDoCartao limiteDoCartao({
  required int limite,
  required List<ParcelaDoCartao> parcelas,
  required String atual,
  required Set<String> competenciasPagas,
  Set<String> competenciasEmAberto = const {},
  Map<String, int> faturasDigitadas = const {},
}) {
  // Fatura em aberto com o total digitado ocupa o que foi digitado: as compras
  // dela podem nem ter sido lançadas.
  var usado = faturasDigitadas.values.fold(0, (soma, valor) => soma + valor);
  for (final item in parcelas) {
    final competencia = item.parcela.competencia;
    if (faturasDigitadas.containsKey(competencia)) continue;
    if (competenciasPagas.contains(competencia)) continue;
    final passou = competencia.compareTo(atual) < 0;
    if (passou && !competenciasEmAberto.contains(competencia)) continue;
    usado += item.parcela.valor;
  }
  return LimiteDoCartao(limite: limite, usado: usado);
}
