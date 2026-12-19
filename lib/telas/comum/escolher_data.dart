import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/datas.dart';

/// Abre o calendário. Quem prefere digitar escreve só os números.
Future<DateTime?> escolherData(
  BuildContext context, {
  DateTime? inicial,
  required DateTime primeira,
}) async {
  final escolhida = await showDatePicker(
    context: context,
    initialDate: inicial ?? DateTime.now(),
    firstDate: primeira,
    lastDate: DateTime(2100),
    calendarDelegate: const _CalendarioComBarras(),
  );
  return escolhida == null ? null : somenteDia(escolhida);
}

class _CalendarioComBarras extends GregorianCalendarDelegate {
  const _CalendarioComBarras();

  @override
  List<TextInputFormatter> keyboardInputFormatters(
    MaterialLocalizations localizations,
  ) => const [FormatoDeData()];

  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) => lerData(inputString ?? '');
}

/// Lê dd/mm/aaaa ou dd/mm/aa. Nulo quando o dia não existe.
DateTime? lerData(String texto) {
  final partes = RegExp(r'^(\d{2})/(\d{2})/(\d{4}|\d{2})$')
      .firstMatch(texto.trim());
  if (partes == null) return null;
  final dia = int.parse(partes[1]!);
  final mes = int.parse(partes[2]!);
  final ano = int.parse(partes[3]!);
  final data = DateTime(ano < 100 ? 2000 + ano : ano, mes, dia);
  return data.day == dia && data.month == mes ? data : null;
}

/// Põe as barras sozinho: 07072027 vira 07/07/2027.
class FormatoDeData extends TextInputFormatter {
  const FormatoDeData();

  static final _naoDigito = RegExp(r'\D');
  static final _completa = RegExp(r'^(\d{1,2})\D(\d{1,2})\D(\d{4}|\d{2})$');
  static final _digitandoBarra = RegExp(r'^(?:\d\d/)?\d{1,2}[/.\- ]$');

  static String _comBarras(String digitos) => [
    for (final (inicio, fim) in const [(0, 2), (2, 4), (4, 8)])
      if (digitos.length > inicio)
        digitos.substring(inicio, fim.clamp(inicio, digitos.length)),
  ].join('/');

  static TextEditingValue _noFim(String texto) => TextEditingValue(
    text: texto,
    selection: TextSelection.collapsed(offset: texto.length),
  );

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final texto = newValue.text;

    // Data colada inteira, como 7/7/2027.
    final trocouTudo =
        oldValue.text.isEmpty ||
        (oldValue.selection.start == 0 &&
            oldValue.selection.end == oldValue.text.length);
    final colada = trocouTudo ? _completa.firstMatch(texto.trim()) : null;
    if (colada != null) {
      return _noFim(
        '${colada[1]!.padLeft(2, '0')}/${colada[2]!.padLeft(2, '0')}'
        '/${colada[3]}',
      );
    }

    // Quem digita a própria barra depois de um número só: 7/ vira 07/.
    if (texto.length > oldValue.text.length &&
        _digitandoBarra.hasMatch(texto)) {
      final digitos = texto.replaceAll(_naoDigito, '');
      final completos = digitos.length.isOdd
          ? '${digitos.substring(0, digitos.length - 1)}'
                '0${digitos[digitos.length - 1]}'
          : digitos;
      return _noFim('${_comBarras(completos)}/');
    }

    final digitos = texto.replaceAll(_naoDigito, '');
    if (digitos.length > 8) return oldValue;
    final formatado = _comBarras(digitos);

    // O cursor fica depois do mesmo número em que estava.
    final cursor = newValue.selection.end;
    if (cursor < 0 || cursor >= texto.length) return _noFim(formatado);
    final antes = texto.substring(0, cursor).replaceAll(_naoDigito, '').length;
    return TextEditingValue(
      text: formatado,
      selection: TextSelection.collapsed(
        offset: _comBarras(digitos.substring(0, antes)).length,
      ),
    );
  }
}
