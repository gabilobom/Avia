import '../core/datas.dart';
import '../dados/banco.dart' show Entrada, QuemArca;
import '../servicos/parcelas_compartilhadas.dart';
import 'modelos.dart';
import 'periodo.dart';
import 'situacao.dart';

class Pendencias {
  final boletos = <BoletoDetalhado>[];
  final cobrancas = <CobrancaDetalhada>[];

  bool get vazia => boletos.isEmpty && cobrancas.isEmpty;
}

class Resumo {
  final vencidas = Pendencias();
  final hoje = Pendencias();
  final proximas = Pendencias();
  final semCodigo = <BoletoDetalhado>[];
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
    if (item.saldo == 0) continue;
    resumo.totalAReceber += item.saldo;
    if (noPeriodo(
      item.cobranca.vencimento,
      quitado: false,
      mes: escolhido,
      hoje: hoje,
    )) {
      resumo.aReceberNoMes += item.saldo;
    }
    grupoDe(item.cobranca.vencimento)?.cobrancas.add(item);
  }

  for (final item in compartilhadas) {
    if (item.saldo == 0) continue;
    resumo.totalBoletos += item.saldo;
    if (noPeriodo(
      item.vencimento,
      quitado: false,
      mes: escolhido,
      hoje: hoje,
    )) {
      resumo.totalDoMes += item.saldo;
    }
    if (estaVencido(item.vencimento, hoje)) {
      resumo.atrasadas++;
    }
  }

  for (final entrada in entradas) {
    final doMes =
        entrada.data.year == escolhido.year &&
        entrada.data.month == escolhido.month;
    if (doMes && entrada.recebidoEm == null) {
      resumo.entradasNoMes += entrada.valor;
    }
  }
  resumo.aReceberNoMes += resumo.entradasNoMes;

  resumo.atrasadas +=
      resumo.vencidas.boletos.length + resumo.vencidas.cobrancas.length;
  return resumo;
}
