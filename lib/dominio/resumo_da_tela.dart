import '../core/datas.dart';
import '../core/dinheiro.dart';
import '../servicos/parcelas_compartilhadas.dart';
import 'modelos.dart';

/// Quantas contas cabem no widget quando ele está no maior tamanho.
const contasNoWidget = 5;

/// O que o widget mostra. [proximas] tem uma conta por linha, com data, nome e
/// valor separados por tabulação: é o formato que AviaWidget.kt lê.
typedef ResumoDaTela = ({String titulo, String detalhe, String proximas});

String _linhas(
  List<BoletoDetalhado> boletos,
  List<ParcelaCompartilhada> compartilhadas,
) {
  String limpo(String texto) => texto.replaceAll(RegExp(r'\s+'), ' ').trim();
  final itens = [
    for (final b in boletos)
      (
        vence: b.boleto.vencimento,
        nome: b.boleto.descricao,
        valor: b.boleto.valorCentavos,
      ),
    for (final p in compartilhadas)
      (vence: p.vencimento, nome: p.descricao, valor: p.saldo),
  ]..sort((a, b) => a.vence.compareTo(b.vence));
  return [
    for (final item in itens.take(contasNoWidget))
      [
        formatarData(item.vence).substring(0, 5),
        limpo(item.nome),
        if (item.valor case final valor?) formatarCentavos(valor) else '',
      ].join('\t'),
  ].join('\n');
}

ResumoDaTela resumoDaTela({
  required List<BoletoDetalhado> boletos,
  required List<CobrancaDetalhada> cobrancas,
  required DateTime hoje,
  required bool ocultarValores,
  List<ParcelaCompartilhada> compartilhadas = const [],
}) {
  final abertos = boletos.where((b) => b.boleto.pagoEm == null);
  final compartilhadasAbertas = compartilhadas.where((p) => !p.quitada);
  final hojeVence = abertos.where((b) => b.boleto.vencimento == hoje).toList();
  final compartilhadasHoje = compartilhadasAbertas
      .where((p) => p.vencimento == hoje)
      .toList();
  final atrasados =
      abertos.where((b) => b.boleto.vencimento.isBefore(hoje)).length +
      compartilhadasAbertas.where((p) => p.vencimento.isBefore(hoje)).length;
  final doMes = abertos.where(
    (b) =>
        b.boleto.vencimento.year == hoje.year &&
        b.boleto.vencimento.month == hoje.month,
  );
  final compartilhadasMes = compartilhadasAbertas.where(
    (p) =>
        !p.dinheiroDoCredor &&
        p.vencimento.year == hoje.year &&
        p.vencimento.month == hoje.month,
  );
  final totalHoje =
      hojeVence.fold<int>(0, (s, b) => s + (b.boleto.valorCentavos ?? 0)) +
      compartilhadasHoje.fold<int>(0, (s, p) => s + p.saldo);
  final totalMes =
      doMes.fold<int>(0, (s, b) => s + (b.boleto.valorCentavos ?? 0)) +
      compartilhadasMes.fold<int>(0, (s, p) => s + p.saldo);
  final qtdHoje = hojeVence.length + compartilhadasHoje.length;
  final receber = cobrancas.fold(0, (s, c) => s + c.saldo);
  final titulo = qtdHoje == 0
      ? 'Nada vence hoje'
      : ocultarValores
      ? '$qtdHoje conta(s) vencem hoje'
      : '$qtdHoje hoje · ${formatarCentavos(totalHoje)}';
  final partes = [
    if (atrasados > 0) '$atrasados em atraso',
    if (!ocultarValores) ...[
      'Mês: ${formatarCentavos(totalMes)}',
      if (receber > 0) 'Receber: ${formatarCentavos(receber)}',
    ],
  ];
  return (
    titulo: titulo,
    detalhe: partes.isEmpty ? 'Contas em dia' : partes.join(' · '),
    // Com o bloqueio ligado nem o nome das contas aparece na tela inicial.
    proximas: ocultarValores
        ? ''
        : _linhas(abertos.toList(), compartilhadasAbertas.toList()),
  );
}
