DateTime somenteDia(DateTime data) => DateTime(data.year, data.month, data.day);

DateTime somarDias(DateTime data, int dias) =>
    DateTime(data.year, data.month, data.day + dias);

String _doisDigitos(int numero) => numero.toString().padLeft(2, '0');

String formatarData(DateTime data) =>
    '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year}';

String dataParaTexto(DateTime data) =>
    '${data.year}-${_doisDigitos(data.month)}-${_doisDigitos(data.day)}';

String competenciaDe(DateTime data) =>
    '${data.year}-${_doisDigitos(data.month)}';
