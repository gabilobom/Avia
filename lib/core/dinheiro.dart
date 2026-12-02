import 'package:intl/intl.dart';

final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

String formatarCentavos(int centavos) => _moeda.format(centavos / 100);

String comMilhar(String digitos) =>
    digitos.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

String centavosParaCampo(int centavos) =>
    '${comMilhar('${centavos ~/ 100}')},'
    '${(centavos % 100).toString().padLeft(2, '0')}';

int? lerCentavos(String texto) {
  var valor = texto.replaceAll('R\$', '').replaceAll(RegExp(r'\s'), '');
  if (valor.contains(',')) {
    valor = valor.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(valor)) {
    valor = valor.replaceAll('.', '');
  }
  final partes = RegExp(r'^(\d{1,12})(?:\.(\d{1,2}))?$').firstMatch(valor);
  if (partes == null) return null;
  final centavos = (partes.group(2) ?? '').padRight(2, '0');
  return int.parse(partes.group(1)!) * 100 + int.parse(centavos);
}
