import '../core/datas.dart';
import '../dados/banco.dart';
import 'modelos.dart';

/// A conta que o app usa quando o lançamento não diz de qual conta veio o
/// dinheiro: a que eu marquei como principal ou, se eu só tenho uma, essa.
/// Com várias contas e nenhuma principal não há palpite honesto.
int? contaPadrao(Iterable<ContaBancaria> contas) {
  final minhas = [
    for (final conta in contas)
      if (conta.pessoaId == null) conta,
  ];
  final principal = minhas.where((c) => c.principal).firstOrNull;
  if (principal != null) return principal.id;
  return minhas.length == 1 ? minhas.single.id : null;
}

/// Quanto saiu de fato por um boleto: o valor pago, quando foi diferente do
/// valor do boleto (multa, juros, desconto, pagamento parcial).
int valorQueSaiu(Boleto boleto) =>
    boleto.valorPago ?? boleto.valorCentavos ?? 0;

/// O mês (AAAA-MM) em que a conta pesa no orçamento: o do vencimento, a não
/// ser que ela tenha sido paga adiantada com o dinheiro de outro mês.
String orcamentoDoBoleto(Boleto boleto) =>
    boleto.mesDoOrcamento ??
    (boleto.cartaoId == null ? null : boleto.competencia) ??
    competenciaDe(boleto.vencimento);

/// Saldo de uma conta bancária minha, só com o que já aconteceu: o saldo
/// inicial informado, mais o que caiu nela, menos o que saiu dela. Previsão
/// de saldo quem faz é a tela de Finanças; aqui é o que tem hoje.
class SaldoDaConta {
  const SaldoDaConta({
    required this.conta,
    required this.inicial,
    required this.entrou,
    required this.saiu,
    required this.informado,
  });

  final ContaBancaria conta;
  final int inicial;
  final int entrou;
  final int saiu;

  /// Falso quando a conta não tem saldo inicial nem movimento nenhum: aí não
  /// há saldo para mostrar, e dizer "R$ 0,00" seria mentira.
  final bool informado;

  int get saldo => inicial + entrou - saiu;

  int get movimento => entrou - saiu;
}

SaldoDaConta saldoDaConta({
  required ContaBancaria conta,
  required List<Entrada> entradas,
  required List<BoletoDetalhado> boletos,
  required List<ParcelaDaCompra> parcelas,
  List<Recebimento> recebimentos = const [],
  List<TransferenciaDeConta> transferencias = const [],
  List<MovimentoDeReserva> reservas = const [],
  List<MovimentoDeInvestimento> investimentos = const [],
}) {
  var entrou = 0;
  var saiu = 0;
  var movimentos = 0;

  for (final entrada in entradas) {
    if (entrada.contaId != conta.id || entrada.recebidoEm == null) continue;
    entrou += entrada.valor;
    movimentos++;
  }
  for (final item in boletos) {
    final boleto = item.boleto;
    if (boleto.contaId != conta.id || boleto.pagoEm == null) continue;
    saiu += valorQueSaiu(boleto);
    movimentos++;
  }
  // Compra sem cartão sai da conta na hora. Cada parcela é contada uma vez,
  // mesmo que a compra tenha sido dividida com outras pessoas: o dinheiro
  // saiu todo da minha conta e o que volta entra como recebimento.
  final contadas = <int>{};
  for (final item in parcelas) {
    if (item.compra.contaId != conta.id || item.compra.cartaoId != null) {
      continue;
    }
    if (!contadas.add(item.parcela.id)) continue;
    saiu += item.parcela.valor;
    movimentos++;
  }
  // O que as outras pessoas me devolveram volta para a conta onde caiu.
  for (final recebimento in recebimentos) {
    if (recebimento.contaId != conta.id) continue;
    entrou += recebimento.valor;
    movimentos++;
  }
  // Guardar na reserva tira da conta; retirar devolve.
  for (final movimento in reservas) {
    if (movimento.contaId != conta.id) continue;
    if (movimento.valor > 0) {
      saiu += movimento.valor;
    } else {
      entrou += -movimento.valor;
    }
    movimentos++;
  }
  // Aplicar tira da conta; resgatar devolve.
  for (final movimento in investimentos) {
    if (movimento.contaId != conta.id) continue;
    if (movimento.valor > 0) {
      saiu += movimento.valor;
    } else {
      entrou += -movimento.valor;
    }
    movimentos++;
  }
  // Transferência não é gasto nem entrada: sai de uma conta e cai na outra.
  for (final item in transferencias) {
    if (item.deContaId == conta.id) {
      saiu += item.valor;
      movimentos++;
    }
    if (item.paraContaId == conta.id) {
      entrou += item.valor;
      movimentos++;
    }
  }

  return SaldoDaConta(
    conta: conta,
    inicial: conta.saldoInicial ?? 0,
    entrou: entrou,
    saiu: saiu,
    informado: conta.saldoInicial != null || movimentos > 0,
  );
}

/// Saldo inicial que faz a conta mostrar o saldo [informado], mantendo todo o
/// movimento lançado. Quando o app e o banco não batem, quase sempre faltou
/// lançar alguma coisa antiga: corrigir o ponto de partida acerta o saldo de
/// hoje sem inventar um lançamento que não aconteceu.
int saldoInicialParaAjuste(SaldoDaConta saldo, int informado) =>
    informado - saldo.movimento;
