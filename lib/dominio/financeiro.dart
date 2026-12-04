import '../core/datas.dart';
import '../core/dinheiro.dart';
import '../dados/banco.dart';
import '../servicos/parcelas_compartilhadas.dart';
import 'modelos.dart';

const semCategoria = 'Sem categoria';

class Financas {
  int boletosPagos = 0;
  int boletosPendentes = 0;
  int boletosDaFamilia = 0;
  int fatura = 0;
  int reembolsavel = 0;
  int aReceber = 0;
  int recebidoNoMes = 0;
  int entradas = 0;
  final porCategoria = <String, int>{};

  int get meusBoletos => boletosPagos + boletosPendentes;

  int get minhaParteNoCartao => fatura - reembolsavel;

  int get meusGastos => meusBoletos + minhaParteNoCartao;

  int get saldoPrevisto => entradas + reembolsavel - meusBoletos - fatura;
}

class DadosFinanceiros {
  const DadosFinanceiros({
    required this.boletos,
    required this.cobrancas,
    required this.parcelas,
    required this.recebimentos,
    required this.entradas,
    required this.categorias,
    this.compartilhadas = const [],
  });

  final List<BoletoDetalhado> boletos;
  final List<CobrancaDetalhada> cobrancas;
  final List<ParcelaDaCompra> parcelas;
  final List<Recebimento> recebimentos;
  final List<Entrada> entradas;
  final List<Categoria> categorias;
  final List<ParcelaCompartilhada> compartilhadas;
}

Financas financasDoMes(DadosFinanceiros dados, DateTime mes) {
  final competencia = competenciaDe(mes);
  bool noMes(DateTime data) => competenciaDe(data) == competencia;
  final nomes = {for (final c in dados.categorias) c.id: c.nome};
  final financas = Financas();

  void somarCategoria(int? id, int valor) {
    if (valor <= 0) return;
    final nome = nomes[id] ?? semCategoria;
    financas.porCategoria[nome] = (financas.porCategoria[nome] ?? 0) + valor;
  }

  for (final item in dados.boletos) {
    final boleto = item.boleto;
    if (!noMes(boleto.vencimento) || boleto.cartaoId != null) continue;
    final valor = boleto.valorCentavos ?? 0;
    if (boleto.quemArca == QuemArca.familia) {
      financas.boletosDaFamilia += valor;
      continue;
    }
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

  for (final item in dados.parcelas) {
    if (item.parcela.competencia != competencia) continue;
    final cobrado = cobradoPorParcela[item.parcela.id] ?? 0;
    financas.fatura += item.parcela.valor;
    financas.reembolsavel += cobrado;
    somarCategoria(item.compra.categoriaId, item.parcela.valor - cobrado);
  }

  for (final recebimento in dados.recebimentos) {
    if (noMes(recebimento.recebidoEm)) {
      financas.recebidoNoMes += recebimento.valor;
    }
  }
  for (final entrada in dados.entradas) {
    if (noMes(entrada.data)) financas.entradas += entrada.valor;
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
          valor(item.boleto.valorCentavos),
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
    for (final entrada in dados.entradas)
      if (noMes(entrada.data))
        [
          'Entrada',
          entrada.descricao,
          '',
          '',
          formatarData(entrada.data),
          valor(entrada.valor),
          '',
        ],
  ];
  return '\u{FEFF}${linhas.map((l) => l.map(_celula).join(';')).join('\r\n')}';
}
