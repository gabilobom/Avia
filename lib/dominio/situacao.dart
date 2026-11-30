import '../core/datas.dart';
import 'modelos.dart';

const diasProximos = 7;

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

enum Tom { neutro, apagado, alerta, hoje, breve }

(String, Tom)? etiquetaDoPrazo({
  required DateTime vencimento,
  required DateTime hoje,
}) {
  if (estaVencido(vencimento, hoje)) return ('Em atraso', Tom.alerta);
  if (vencimento == hoje) return ('Vence hoje', Tom.hoje);
  if (!vencimento.isAfter(somarDias(hoje, diasProximos))) {
    return ('Vence em breve', Tom.breve);
  }
  return null;
}
