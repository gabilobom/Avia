import '../core/datas.dart';
import 'boleto.dart';
import 'modelos.dart';

const diasProximos = 7;

enum SituacaoBoleto {
  faltaCodigo('Falta o código'),
  naoConferido('Código não conferido'),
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

bool codigoConferido(String codigo) =>
    lerCodigoBoleto(codigo, DateTime(2000)) != null;

SituacaoBoleto situacaoDoBoleto(BoletoDetalhado item) {
  if (item.boleto.pagoEm != null) return SituacaoBoleto.paga;
  if (item.faltaCodigo) return SituacaoBoleto.faltaCodigo;
  if (item.boleto.enviadoEm != null) return SituacaoBoleto.repassada;
  if (item.codigo == null) return SituacaoBoleto.pronta;
  if (!codigoConferido(item.codigo!)) return SituacaoBoleto.naoConferido;
  return SituacaoBoleto.pronta;
}

SituacaoCobranca situacaoDaCobranca(CobrancaDetalhada item) {
  if (item.saldo == 0) return SituacaoCobranca.recebida;
  if (item.recebido > 0) return SituacaoCobranca.parcial;
  if (item.cobranca.enviadaEm != null) return SituacaoCobranca.enviada;
  return SituacaoCobranca.aCobrar;
}

/// A situação só merece etiqueta quando diz algo que a pessoa precisa ver.
/// "Pronta" e "A cobrar" são o estado normal de quem está em aberto, e "Paga"
/// e "Recebida" já aparecem no valor riscado: etiquetá-las enche a lista de
/// selos que não pedem nada.
String? etiquetaDoBoleto(BoletoDetalhado item) =>
    switch (situacaoDoBoleto(item)) {
      SituacaoBoleto.pronta || SituacaoBoleto.paga => null,
      final situacao => situacao.rotulo,
    };

String? etiquetaDaCobranca(CobrancaDetalhada item) =>
    switch (situacaoDaCobranca(item)) {
      SituacaoCobranca.aCobrar || SituacaoCobranca.recebida => null,
      final situacao => situacao.rotulo,
    };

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
