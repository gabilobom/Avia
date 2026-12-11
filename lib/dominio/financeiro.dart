import '../core/datas.dart';
import '../core/dinheiro.dart';
import '../dados/banco.dart';
import '../servicos/parcelas_compartilhadas.dart';
import 'contas.dart';
import 'modelos.dart';

const semCategoria = 'Sem categoria';

class Financas {
  /// Boletos meus (sai do meu dinheiro) já pagos no mês.
  int boletosPagos = 0;

  /// Boletos meus ainda em aberto no mês.
  int boletosPendentes = 0;

  /// Boletos que outra pessoa arca. Entram na lista do mês, não no meu saldo.
  int boletosDaFamilia = 0;

  /// Parcelas do mês nos cartões que são meus.
  int fatura = 0;

  /// Faturas dos meus cartões desse mês que já foram pagas.
  int faturaPaga = 0;

  /// O que outras pessoas me devem dessas parcelas do cartão.
  int reembolsavelDoCartao = 0;

  /// Parcelas do mês de compras e rateios que eu paguei sem cartão.
  int comprasSemCartao = 0;

  /// O que outras pessoas me devem desses rateios.
  int reembolsavelSemCartao = 0;

  int aReceber = 0;
  int recebidoNoMes = 0;

  /// Tudo que entra no mês, recebido ou não: é a base do saldo.
  int entradas = 0;

  /// Parte das entradas que já caiu na conta.
  int entradasRecebidas = 0;

  /// Quanto foi guardado em reservas no mês, já descontadas as retiradas.
  int guardado = 0;

  final porCategoria = <String, int>{};

  int get reembolsavel => reembolsavelDoCartao + reembolsavelSemCartao;

  int get meusBoletos => boletosPagos + boletosPendentes;

  int get minhaParteNoCartao => fatura - reembolsavelDoCartao;

  int get minhaParteNosRateios => comprasSemCartao - reembolsavelSemCartao;

  int get meusGastos => meusBoletos + minhaParteNoCartao + minhaParteNosRateios;

  /// O que sobra das entradas do mês depois de tudo que sai do meu dinheiro,
  /// contando o que já foi pago. É o mesmo número no Início e em Finanças.
  int get saldoPrevisto => entradas - meusGastos;

  /// A sobra depois do que você se comprometeu a guardar. Retirada de reserva
  /// não entra como entrada: ela só desfaz o que tinha sido guardado.
  int get sobraLivre => saldoPrevisto - (guardado > 0 ? guardado : 0);

  /// Saldo só com o dinheiro que já entrou e o que já saiu de fato. A fatura
  /// conta pelo valor pago: enquanto ela está em aberto, não aconteceu.
  int get saldoRealizado =>
      entradasRecebidas + recebidoNoMes - boletosPagos - faturaPaga;
}

class DadosFinanceiros {
  const DadosFinanceiros({
    required this.boletos,
    required this.cobrancas,
    required this.parcelas,
    required this.recebimentos,
    required this.entradas,
    required this.categorias,
    this.cartoes = const [],
    this.compartilhadas = const [],
    this.pagamentosDeGrupo = const [],
    this.movimentosDeReserva = const [],
    this.eu,
  });

  final List<BoletoDetalhado> boletos;
  final List<CobrancaDetalhada> cobrancas;
  final List<ParcelaDaCompra> parcelas;
  final List<Recebimento> recebimentos;
  final List<Entrada> entradas;
  final List<Categoria> categorias;
  final List<CartaoDeCredito> cartoes;
  final List<ParcelaCompartilhada> compartilhadas;
  final List<PagamentoComPartes> pagamentosDeGrupo;
  final List<MovimentoDeReserva> movimentosDeReserva;

  /// Id da pessoa que sou eu, para saber a minha parte nos gastos de grupo.
  final int? eu;
}

Financas financasDoMes(DadosFinanceiros dados, DateTime mes) {
  final competencia = competenciaDe(mes);
  bool noMes(DateTime data) => competenciaDe(data) == competencia;
  final nomes = {for (final c in dados.categorias) c.id: c.nome};
  final financas = Financas();
  // Cartão sem dono é meu. O cartão de outra pessoa não sai do meu bolso:
  // as compras dele ficam fora dos meus gastos e do meu saldo.
  final meusCartoes = {
    for (final cartao in dados.cartoes)
      if (cartao.pessoaId == null) cartao.id,
  };
  bool cartaoMeu(int? id) {
    if (id == null) return true;
    final cartao = dados.cartoes.where((c) => c.id == id).firstOrNull;
    return cartao == null || cartao.pessoaId == null;
  }

  void somarCategoria(int? id, int valor) {
    // Estorno entra negativo e abate da categoria da compra original.
    if (valor == 0) return;
    final nome = nomes[id] ?? semCategoria;
    financas.porCategoria[nome] = (financas.porCategoria[nome] ?? 0) + valor;
  }

  for (final item in dados.boletos) {
    final boleto = item.boleto;
    if (!noMes(boleto.vencimento) || boleto.cartaoId != null) continue;
    // Boleto de outra pessoa só pesa no meu saldo depois de pago: o que saiu
    // do meu bolso tem que ser descontado, de quem for.
    if (boleto.quemArca == QuemArca.familia && boleto.pagoEm == null) {
      financas.boletosDaFamilia += boleto.valorCentavos ?? 0;
      continue;
    }
    // Pago vale o que saiu da conta: multa e juros contam, desconto também.
    final valor = boleto.pagoEm == null
        ? boleto.valorCentavos ?? 0
        : valorQueSaiu(boleto);
    if (boleto.pagoEm == null) {
      financas.boletosPendentes += valor;
    } else {
      financas.boletosPagos += valor;
    }
    somarCategoria(boleto.categoriaId, valor);
  }

  final cobradoPorParcela = <int, int>{};
  for (final item in dados.cobrancas) {
    cobradoPorParcela.update(
      item.cobranca.parcelaId,
      (soma) => soma + item.cobranca.valor,
      ifAbsent: () => item.cobranca.valor,
    );
    if (noMes(item.cobranca.vencimento)) financas.aReceber += item.saldo;
  }

  // Soma das parcelas do mês por cartão, para comparar com o valor que a
  // pessoa digitou na fatura.
  final somaPorCartao = <int, int>{};
  for (final item in dados.parcelas) {
    if (item.parcela.competencia != competencia) continue;
    final cartao = item.compra.cartaoId;
    if (!cartaoMeu(cartao)) continue;
    final cobrado = cobradoPorParcela[item.parcela.id] ?? 0;
    if (cartao == null) {
      financas.comprasSemCartao += item.parcela.valor;
      financas.reembolsavelSemCartao += cobrado;
    } else {
      somaPorCartao[cartao] = (somaPorCartao[cartao] ?? 0) + item.parcela.valor;
      financas.reembolsavelDoCartao += cobrado;
    }
    somarCategoria(item.compra.categoriaId, item.parcela.valor - cobrado);
  }

  // Quando a fatura foi digitada à mão, ela vale mais que a soma das parcelas:
  // é o que o banco vai cobrar. Senão as duas telas mostrariam números
  // diferentes para a mesma fatura.
  final digitadas = <int, int>{};
  for (final item in dados.boletos) {
    final boleto = item.boleto;
    final cartao = boleto.cartaoId;
    if (cartao == null) continue;
    if (boleto.competencia != competencia) continue;
    if (!meusCartoes.contains(cartao)) {
      // Fatura de cartão de outra pessoa que eu paguei: saiu do meu bolso.
      if (boleto.pagoEm != null) financas.boletosPagos += valorQueSaiu(boleto);
      continue;
    }
    if (boleto.pagoEm != null) {
      // Fatura paga vale o que saiu da conta, mesmo que as compras dela não
      // tenham sido lançadas uma a uma: o dinheiro já foi.
      financas.faturaPaga += valorQueSaiu(boleto);
      digitadas[cartao] = valorQueSaiu(boleto);
      continue;
    }
    if (!boleto.valorDigitado) continue;
    if (boleto.valorCentavos case final valor?) digitadas[cartao] = valor;
  }
  for (final cartao in {...somaPorCartao.keys, ...digitadas.keys}) {
    // Estorno maior que a fatura não vira fatura negativa: o banco abate o
    // resto da próxima.
    final valor = digitadas[cartao] ?? somaPorCartao[cartao] ?? 0;
    financas.fatura += valor < 0 ? 0 : valor;
  }

  for (final recebimento in dados.recebimentos) {
    if (noMes(recebimento.recebidoEm)) {
      financas.recebidoNoMes += recebimento.valor;
    }
  }
  for (final entrada in dados.entradas) {
    if (!noMes(entrada.data)) continue;
    financas.entradas += entrada.valor;
    if (entrada.recebidoEm != null) financas.entradasRecebidas += entrada.valor;
  }
  // Gasto de grupo é rateio como qualquer outro: entra pela minha parte. Se
  // fui eu que paguei, sai inteiro e o resto das pessoas me deve.
  for (final item in dados.pagamentosDeGrupo) {
    final pagamento = item.pagamento;
    if (!noMes(pagamento.data)) continue;
    final minha = dados.eu == null ? 0 : item.partes[dados.eu] ?? 0;
    if (dados.eu != null && pagamento.pagadorId == dados.eu) {
      financas.comprasSemCartao += pagamento.valor;
      financas.reembolsavelSemCartao += pagamento.valor - minha;
    } else {
      financas.comprasSemCartao += minha;
    }
    somarCategoria(null, minha);
  }
  for (final movimento in dados.movimentosDeReserva) {
    if (noMes(movimento.data)) financas.guardado += movimento.valor;
  }
  for (final item in dados.compartilhadas) {
    if (!noMes(item.vencimento)) continue;
    if (item.saldo == 0) {
      financas.boletosPagos += item.valor;
    } else {
      if (item.recebido > 0) financas.boletosPagos += item.recebido;
      financas.boletosPendentes += item.saldo;
    }
    somarCategoria(null, item.valor);
  }
  return financas;
}

String _celula(String texto) {
  final seguro = RegExp(r'^[=+\-@\t\r]').hasMatch(texto) ? "'$texto" : texto;
  return '"${seguro.replaceAll('"', '""')}"';
}

String csvDoMes(DadosFinanceiros dados, DateTime mes) {
  final competencia = competenciaDe(mes);
  bool noMes(DateTime data) => competenciaDe(data) == competencia;
  final nomes = {for (final c in dados.categorias) c.id: c.nome};
  String valor(int? centavos) =>
      centavos == null ? '' : centavosParaCampo(centavos);

  final linhas = <List<String>>[
    ['Tipo', 'Descrição', 'Pessoa', 'Categoria', 'Data', 'Valor', 'Situação'],
    for (final item in dados.boletos)
      if (noMes(item.boleto.vencimento) && item.boleto.cartaoId == null)
        [
          'Boleto',
          item.boleto.descricao,
          item.responsavel?.nome ?? '',
          nomes[item.boleto.categoriaId] ?? '',
          formatarData(item.boleto.vencimento),
          valor(item.boleto.valorPago ?? item.boleto.valorCentavos),
          item.boleto.pagoEm == null ? 'Em aberto' : 'Pago',
        ],
    for (final item in dados.cobrancas)
      if (noMes(item.cobranca.vencimento))
        [
          'Cobrança',
          item.titulo,
          item.pessoa.nome,
          nomes[item.compra.categoriaId] ?? '',
          formatarData(item.cobranca.vencimento),
          valor(item.cobranca.valor),
          item.saldo == 0
              ? 'Recebida'
              : 'Falta ${centavosParaCampo(item.saldo)}',
        ],
    for (final item in dados.parcelas)
      if (item.parcela.competencia == competencia)
        [
          item.compra.cartaoId == null ? 'Compra' : 'Parcela do cartão',
          item.compra.qtdParcelas > 1
              ? '${item.compra.descricao} '
                    '(${item.parcela.numero}/${item.compra.qtdParcelas})'
              : item.compra.descricao,
          '',
          nomes[item.compra.categoriaId] ?? '',
          formatarData(item.compra.dataCompra),
          valor(item.parcela.valor),
          '',
        ],
    for (final item in dados.pagamentosDeGrupo)
      if (noMes(item.pagamento.data))
        [
          'Gasto de grupo',
          item.pagamento.descricao,
          '',
          '',
          formatarData(item.pagamento.data),
          valor(item.pagamento.valor),
          item.pagamento.pagadorId == dados.eu
              ? 'Paguei'
              : 'Pagou outra pessoa',
        ],
    for (final entrada in dados.entradas)
      if (noMes(entrada.data))
        [
          'Entrada',
          entrada.descricao,
          '',
          '',
          formatarData(entrada.data),
          valor(entrada.valor),
          entrada.recebidoEm == null ? 'A receber' : 'Recebida',
        ],
  ];
  return '\u{FEFF}${linhas.map((l) => l.map(_celula).join(';')).join('\r\n')}';
}
