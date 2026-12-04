import '../core/datas.dart';
import '../core/dinheiro.dart';
import 'modelos.dart';

const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String nomeDoMes(DateTime data) => _meses[data.month - 1];

String _saudacao(String? nome) => nome == null ? 'Oi!' : 'Oi, $nome!';

String mensagemDoBoleto(BoletoDetalhado item) {
  final responsavel = item.responsavel;
  final nome = responsavel == null || responsavel.ehEu
      ? null
      : responsavel.nome;
  final valor = item.boleto.valorCentavos;
  return [
    item.ehPix
        ? '${_saudacao(nome)} Segue conta para pagar por Pix:'
        : '${_saudacao(nome)} Segue boleto para pagamento:',
    'Conta: ${item.boleto.descricao}',
    if (valor != null) 'Valor: ${formatarCentavos(valor)}',
    'Vencimento: ${formatarData(item.boleto.vencimento)}',
    if (item.paraPagar case final codigo?)
      item.ehPix ? 'Pix: $codigo' : 'Código de barras: $codigo',
  ].join('\n');
}

String mensagemDeBoletosEmLote({
  required String nome,
  required List<BoletoDetalhado> itens,
}) {
  final total = itens.fold<int>(
    0,
    (soma, item) => soma + (item.boleto.valorCentavos ?? 0),
  );
  return [
    '${_saudacao(nome)} Seguem as contas para pagamento:',
    for (final item in itens) ...[
      '',
      '• ${item.boleto.descricao}'
          '${item.boleto.valorCentavos != null ? ' — ${formatarCentavos(item.boleto.valorCentavos!)}' : ''}'
          ' (vence ${formatarData(item.boleto.vencimento)})',
      if (item.paraPagar case final codigo?)
        item.ehPix ? 'Pix: $codigo' : 'Código: $codigo',
    ],
    if (total > 0) ...['', 'Total: ${formatarCentavos(total)}'],
  ].join('\n');
}

List<CobrancaDetalhada> cobrancasDoMes(
  List<CobrancaDetalhada> todas, {
  required int pessoaId,
  required DateTime mes,
}) {
  final fim = DateTime(mes.year, mes.month + 1, 0);
  return todas
      .where(
        (c) =>
            c.pessoa.id == pessoaId &&
            c.saldo > 0 &&
            !c.cobranca.vencimento.isAfter(fim),
      )
      .toList()
    ..sort((a, b) => a.cobranca.vencimento.compareTo(b.cobranca.vencimento));
}

String mensagemDeCobranca({
  required String nome,
  required DateTime mes,
  required List<CobrancaDetalhada> itens,
  String? chavePix,
}) {
  final datas = itens.map((c) => c.cobranca.vencimento).toSet();
  final total = itens.fold(0, (soma, c) => soma + c.saldo);
  return [
    '${_saudacao(nome)} Segue o que ficou no meu cartão em ${nomeDoMes(mes)}:',
    '',
    for (final item in itens)
      '• ${item.titulo}: ${formatarCentavos(item.saldo)}'
          '${datas.length > 1 ? ' (vence ${formatarData(item.cobranca.vencimento)})' : ''}',
    '',
    'Total: ${formatarCentavos(total)}',
    if (datas.length == 1) 'Vencimento: ${formatarData(datas.single)}',
    if (chavePix != null) 'Pix: $chavePix',
  ].join('\n');
}

String mensagemDoGrupo({
  required String nome,
  required String grupo,
  required List<CobrancaDetalhada> itens,
  String? chavePix,
}) {
  final datas = itens.map((c) => c.cobranca.vencimento).toSet();
  final total = itens.fold(0, (soma, c) => soma + c.saldo);
  return [
    '${_saudacao(nome)} Segue sua parte de $grupo:',
    '',
    for (final item in itens)
      '• ${item.titulo}: ${formatarCentavos(item.saldo)}'
          '${datas.length > 1 ? ' (vence ${formatarData(item.cobranca.vencimento)})' : ''}',
    '',
    'Total: ${formatarCentavos(total)}',
    if (datas.length == 1) 'Vencimento: ${formatarData(datas.single)}',
    if (chavePix != null) 'Pix: $chavePix',
  ].join('\n');
}

Uri linkDoWhatsApp(String mensagem, {String? telefone}) {
  final destino = telefone == null ? '' : '55$telefone';
  return Uri.parse(
    'https://wa.me/$destino?text=${Uri.encodeComponent(mensagem)}',
  );
}
