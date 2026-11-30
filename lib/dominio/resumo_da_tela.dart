import '../core/dinheiro.dart';
import 'modelos.dart';

({String titulo, String detalhe}) resumoDaTela({
  required List<BoletoDetalhado> boletos,
  required List<CobrancaDetalhada> cobrancas,
  required DateTime hoje,
  required bool ocultarValores,
}) {
  final abertos = boletos.where((b) => b.boleto.pagoEm == null);
  final hojeVence = abertos.where((b) => b.boleto.vencimento == hoje).toList();
  final atrasados = abertos.where((b) => b.boleto.vencimento.isBefore(hoje));
  final doMes = abertos.where(
    (b) =>
        b.boleto.vencimento.year == hoje.year &&
        b.boleto.vencimento.month == hoje.month,
  );
  final totalHoje = hojeVence.fold(
    0,
    (s, b) => s + (b.boleto.valorCentavos ?? 0),
  );
  final totalMes = doMes.fold(0, (s, b) => s + (b.boleto.valorCentavos ?? 0));
  final receber = cobrancas.fold(0, (s, c) => s + c.saldo);
  final titulo = hojeVence.isEmpty
      ? 'Nada vence hoje'
      : ocultarValores
      ? '${hojeVence.length} conta(s) vencem hoje'
      : '${hojeVence.length} hoje · ${formatarCentavos(totalHoje)}';
  final partes = [
    if (atrasados.isNotEmpty) '${atrasados.length} em atraso',
    if (!ocultarValores) ...[
      'Mês: ${formatarCentavos(totalMes)}',
      if (receber > 0) 'Receber: ${formatarCentavos(receber)}',
    ],
  ];
  return (
    titulo: titulo,
    detalhe: partes.isEmpty ? 'Contas em dia' : partes.join(' · '),
  );
}
