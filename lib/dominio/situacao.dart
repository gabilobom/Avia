import 'modelos.dart';

enum SituacaoBoleto {
  faltaCodigo('Falta o código'),
  pronta('Pronta'),
  repassada('Repassada'),
  paga('Paga');

  const SituacaoBoleto(this.rotulo);
  final String rotulo;
}

enum SituacaoCobranca {
  aCobrar('A cobrar'),
  enviada('Enviada'),
  parcial('Parcial'),
  recebida('Recebida');

  const SituacaoCobranca(this.rotulo);
  final String rotulo;
}

SituacaoBoleto situacaoDoBoleto(BoletoDetalhado item) {
  if (item.boleto.pagoEm != null) return SituacaoBoleto.paga;
  if (item.codigo == null) return SituacaoBoleto.faltaCodigo;
  if (item.boleto.enviadoEm != null) return SituacaoBoleto.repassada;
  return SituacaoBoleto.pronta;
}

SituacaoCobranca situacaoDaCobranca(CobrancaDetalhada item) {
  if (item.saldo == 0) return SituacaoCobranca.recebida;
  if (item.recebido > 0) return SituacaoCobranca.parcial;
  if (item.cobranca.enviadaEm != null) return SituacaoCobranca.enviada;
  return SituacaoCobranca.aCobrar;
}

bool estaVencido(DateTime vencimento, DateTime hoje) =>
    vencimento.isBefore(hoje);
