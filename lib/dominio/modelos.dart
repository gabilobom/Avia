import '../dados/banco.dart';

class BoletoDetalhado {
  const BoletoDetalhado({required this.boleto, this.responsavel});

  final Boleto boleto;
  final Pessoa? responsavel;

  String? get codigo => boleto.linhaDigitavel ?? boleto.codigoBarras;

  String? get paraPagar => codigo ?? boleto.chavePix;

  bool get ehPix => codigo == null && boleto.chavePix != null;

  bool get ehFatura => boleto.cartaoId != null;

  bool get faltaCodigo => paraPagar == null && !ehFatura;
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

class Membro {
  const Membro({required this.pessoa, required this.cotas});

  final Pessoa pessoa;
  final int cotas;
}

class GrupoComMembros {
  const GrupoComMembros({required this.grupo, required this.membros});

  final Grupo grupo;
  final List<Membro> membros;

  int get totalDePessoas => membros.fold(0, (soma, m) => soma + m.cotas);
}

class ReservaComSaldo {
  const ReservaComSaldo({required this.reserva, required this.saldo});

  final Reserva reserva;
  final int saldo;
}

class PagamentoComPartes {
  const PagamentoComPartes({required this.pagamento, required this.partes});

  final PagamentoDeGrupo pagamento;
  final Map<int, int> partes;
}
