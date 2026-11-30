import '../dados/banco.dart';

class BoletoDetalhado {
  const BoletoDetalhado({required this.boleto, this.responsavel});

  final Boleto boleto;
  final Pessoa? responsavel;

  String? get codigo => boleto.linhaDigitavel ?? boleto.codigoBarras;
}

class CobrancaDetalhada {
  const CobrancaDetalhada({
    required this.cobranca,
    required this.parcela,
    required this.compra,
    required this.pessoa,
    required this.recebido,
  });

  final Cobranca cobranca;
  final Parcela parcela;
  final Compra compra;
  final Pessoa pessoa;
  final int recebido;

  String get titulo => compra.qtdParcelas > 1
      ? '${compra.descricao} (${parcela.numero}/${compra.qtdParcelas})'
      : compra.descricao;

  int get saldo => recebido >= cobranca.valor ? 0 : cobranca.valor - recebido;
}

class ParcelaDaCompra {
  const ParcelaDaCompra({required this.parcela, required this.compra});

  final Parcela parcela;
  final Compra compra;
}
