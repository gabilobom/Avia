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
    required this.compra,
    required this.pessoa,
    required this.recebido,
  });

  final Cobranca cobranca;
  final Compra compra;
  final Pessoa pessoa;
  final int recebido;

  int get saldo => recebido >= cobranca.valor ? 0 : cobranca.valor - recebido;
}
