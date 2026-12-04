class TipoDeBanco {
  const TipoDeBanco(this.chave, this.nome, this.cor, {this.codigo});

  final String chave;
  final String nome;
  final int cor;
  final String? codigo;
}

const outroBanco = TipoDeBanco('outro', 'Outro banco', 0xFF7A7A7A);

const tiposDeBanco = [
  TipoDeBanco('nubank', 'Nubank', 0xFF8A05BE, codigo: '260'),
  TipoDeBanco('itau', 'Itaú', 0xFFEC7000, codigo: '341'),
  TipoDeBanco('bradesco', 'Bradesco', 0xFFCC092F, codigo: '237'),
  TipoDeBanco('bb', 'Banco do Brasil', 0xFFF9D400, codigo: '001'),
  TipoDeBanco('caixa', 'Caixa', 0xFF0070AF, codigo: '104'),
  TipoDeBanco('santander', 'Santander', 0xFFEC0000, codigo: '033'),
  TipoDeBanco('inter', 'Inter', 0xFFFF7A00, codigo: '077'),
  TipoDeBanco('c6', 'C6 Bank', 0xFF242424, codigo: '336'),
  TipoDeBanco('sicredi', 'Sicredi', 0xFF3FA110, codigo: '748'),
  TipoDeBanco('picpay', 'PicPay', 0xFF21C25E, codigo: '380'),
  TipoDeBanco('mercadopago', 'Mercado Pago', 0xFF009EE3, codigo: '323'),
  TipoDeBanco('bnb', 'Banco do Nordeste', 0xFFC8102E, codigo: '004'),
  outroBanco,
];

TipoDeBanco tipoDeBanco(String? chave) =>
    tiposDeBanco.firstWhere((t) => t.chave == chave, orElse: () => outroBanco);

/// O melhor dia para comprar no crédito é o dia seguinte ao fechamento da
/// fatura: a compra só entra na fatura seguinte, o prazo para pagar é o maior.
int melhorDiaDeCompra(int fechamento) => fechamento >= 31 ? 1 : fechamento + 1;

const tiposDeConta = {
  'corrente': 'Conta corrente',
  'poupanca': 'Poupança',
  'pagamento': 'Conta de pagamento',
};

String nomeDoTipoDeConta(String? tipo) =>
    tiposDeConta[tipo] ?? tiposDeConta['corrente']!;
