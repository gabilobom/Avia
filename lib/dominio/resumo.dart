import '../core/datas.dart';
import '../dados/banco.dart' show Entrada, QuemArca;
import '../servicos/parcelas_compartilhadas.dart';
import 'modelos.dart';
import 'periodo.dart';
import 'situacao.dart';

class Pendencias {
  final boletos = <BoletoDetalhado>[];
  final cobrancas = <CobrancaDetalhada>[];

  /// O que outra pessoa lançou para eu pagar.
  final compartilhadas = <ParcelaCompartilhada>[];

  bool get vazia =>
      boletos.isEmpty && cobrancas.isEmpty && compartilhadas.isEmpty;
}

class Resumo {
  final vencidas = Pendencias();
  final hoje = Pendencias();
  final proximas = Pendencias();
  final semCodigo = <BoletoDetalhado>[];

  /// O que forma o total "A receber no mês", para abrir e conferir item a
  /// item: as cobranças com saldo no período e as entradas que ainda não
  /// caíram na conta.
  final cobrancasAReceber = <CobrancaDetalhada>[];
  final entradasAReceber = <Entrada>[];

  /// O que já caiu na conta neste mês. "A receber" conta só o que falta, e
  /// sem isto o mês parece encolher à medida que ela dá baixa: o acumulado
  /// recebido é o que diz que o dinheiro não sumiu, só mudou de estado.
  int recebidoNoMes = 0;
  final cobrancasRecebidas = <CobrancaDetalhada>[];
  final entradasRecebidas = <Entrada>[];

  /// O que forma o total "A pagar no mês": os boletos que saem do meu
  /// dinheiro e as parcelas que outra pessoa compartilhou comigo. Os sem
  /// valor ficam de fora do total, por isso vão numa lista à parte.
  final boletosAPagar = <BoletoDetalhado>[];
  final compartilhadasAPagar = <ParcelaCompartilhada>[];
  final boletosSemValorNoMes = <BoletoDetalhado>[];
  int totalBoletos = 0;
  int totalDoMes = 0;
  int aReceberNoMes = 0;
  int entradasNoMes = 0;
  int atrasadas = 0;
  int boletosSemValor = 0;
  int totalAReceber = 0;

  bool get semPendencias =>
      vencidas.vazia && hoje.vazia && proximas.vazia && semCodigo.isEmpty;
}

Resumo montarResumo({
  required List<BoletoDetalhado> boletos,
  required List<CobrancaDetalhada> cobrancas,
  required DateTime hoje,
  DateTime? mes,
  List<Entrada> entradas = const [],
  List<ParcelaCompartilhada> compartilhadas = const [],
}) {
  final resumo = Resumo();
  final limite = somarDias(hoje, diasProximos);
  final escolhido = mes ?? hoje;

  Pendencias? grupoDe(DateTime vencimento) {
    if (estaVencido(vencimento, hoje)) return resumo.vencidas;
    if (vencimento == hoje) return resumo.hoje;
    if (!vencimento.isAfter(limite)) return resumo.proximas;
    return null;
  }

  for (final item in boletos) {
    if (item.boleto.pagoEm != null) continue;
    // Fatura de cartão sem compra nenhuma não é pendência: não há o que pagar
    // e contá-la como "sem valor informado" só assusta.
    if (item.ehFatura && item.boleto.valorCentavos == null) continue;
    final valor = item.boleto.valorCentavos;
    if (valor == null) {
      if (noPeriodo(
        item.boleto.vencimento,
        quitado: false,
        mes: escolhido,
        hoje: hoje,
      )) {
        resumo.boletosSemValor++;
        resumo.boletosSemValorNoMes.add(item);
      }
    } else if (item.boleto.quemArca == QuemArca.eu) {
      // Só o que sai do meu dinheiro entra nos totais; o resto continua na
      // lista de pendências.
      resumo.totalBoletos += valor;
      if (noPeriodo(
        item.boleto.vencimento,
        quitado: false,
        mes: escolhido,
        hoje: hoje,
      )) {
        resumo.totalDoMes += valor;
        resumo.boletosAPagar.add(item);
      }
    }
    final grupo = grupoDe(item.boleto.vencimento);
    if (grupo != null) {
      grupo.boletos.add(item);
    } else if (item.faltaCodigo) {
      resumo.semCodigo.add(item);
    }
  }

  for (final item in cobrancas) {
    // O que já entrou conta mesmo na cobrança quitada, que o restante do
    // laço ignora, e também no recebimento parcial de uma ainda em aberto.
    if (item.recebido > 0 &&
        noPeriodo(
          item.cobranca.vencimento,
          quitado: item.saldo == 0,
          mes: escolhido,
          hoje: hoje,
        )) {
      resumo.recebidoNoMes += item.recebido.clamp(0, item.cobranca.valor);
      if (item.saldo == 0) resumo.cobrancasRecebidas.add(item);
    }
    if (item.saldo == 0) continue;
    resumo.totalAReceber += item.saldo;
    if (noPeriodo(
      item.cobranca.vencimento,
      quitado: false,
      mes: escolhido,
      hoje: hoje,
    )) {
      resumo.aReceberNoMes += item.saldo;
      resumo.cobrancasAReceber.add(item);
    }
    grupoDe(item.cobranca.vencimento)?.cobrancas.add(item);
  }

  for (final item in compartilhadas) {
    if (item.quitada) continue;
    grupoDe(item.vencimento)?.compartilhadas.add(item);
    if (estaVencido(item.vencimento, hoje)) {
      resumo.atrasadas++;
    }
    // Com o dinheiro de quem lançou, é para pagar mas não pesa no meu mês.
    if (item.dinheiroDoCredor) continue;
    resumo.totalBoletos += item.saldo;
    if (noPeriodo(
      item.vencimento,
      quitado: false,
      mes: escolhido,
      hoje: hoje,
    )) {
      resumo.totalDoMes += item.saldo;
      resumo.compartilhadasAPagar.add(item);
    }
  }

  for (final entrada in entradas) {
    final doMes =
        entrada.data.year == escolhido.year &&
        entrada.data.month == escolhido.month;
    if (!doMes) continue;
    if (entrada.recebidoEm == null) {
      resumo.entradasNoMes += entrada.valor;
      resumo.entradasAReceber.add(entrada);
    } else {
      resumo.recebidoNoMes += entrada.valor;
      resumo.entradasRecebidas.add(entrada);
    }
  }
  resumo.aReceberNoMes += resumo.entradasNoMes;

  resumo.atrasadas +=
      resumo.vencidas.boletos.length + resumo.vencidas.cobrancas.length;
  return resumo;
}
