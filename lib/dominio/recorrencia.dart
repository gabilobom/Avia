import '../core/datas.dart';
import '../dados/tabelas.dart' show Frequencia;

const mesesAFrente = 1;
const mesesDeEntradasAFrente = 12;
const _limiteDeMeses = 24;

DateTime _inicioDe(String competencia) => DateTime.parse('$competencia-01');

List<String> competenciasPendentes(
  String ultima,
  DateTime hoje, {
  int meses = mesesAFrente,
}) {
  final limite = DateTime(hoje.year, hoje.month + meses);
  final partida = _inicioDe(ultima);
  final pendentes = <String>[];
  for (var i = 1; i <= _limiteDeMeses; i++) {
    final mes = DateTime(partida.year, partida.month + i);
    if (mes.isAfter(limite)) break;
    pendentes.add(competenciaDe(mes));
  }
  return pendentes;
}

DateTime dataNaCompetencia(String competencia, int dia) {
  final mes = _inicioDe(competencia);
  final ultimoDia = DateTime(mes.year, mes.month + 1, 0).day;
  return DateTime(mes.year, mes.month, dia > ultimoDia ? ultimoDia : dia);
}

String maiorCompetencia(String a, String b) => a.compareTo(b) >= 0 ? a : b;

String chaveDaOcorrencia(Frequencia frequencia, DateTime data) =>
    switch (frequencia) {
      Frequencia.diaria || Frequencia.semanal => dataParaTexto(data),
      Frequencia.mensal || Frequencia.anual => competenciaDe(data),
    };

DateTime dataDaOcorrencia(Frequencia frequencia, String chave, int dia) =>
    chave.length == 10 ? DateTime.parse(chave) : dataNaCompetencia(chave, dia);

const _limiteDeOcorrencias = 60;

List<String> ocorrenciasPendentes(
  Frequencia frequencia,
  String ultima,
  DateTime hoje, {
  int meses = mesesAFrente,
}) {
  switch (frequencia) {
    case Frequencia.mensal:
      return competenciasPendentes(ultima.substring(0, 7), hoje, meses: meses);
    case Frequencia.anual:
      final limite = DateTime(hoje.year, hoje.month + meses);
      final partida = _inicioDe(ultima.substring(0, 7));
      return [
        for (var i = 1; i <= 5; i++)
          if (!DateTime(partida.year + i, partida.month).isAfter(limite))
            competenciaDe(DateTime(partida.year + i, partida.month)),
      ];
    case Frequencia.diaria:
    case Frequencia.semanal:
      final passo = frequencia == Frequencia.diaria ? 1 : 7;
      final limite = somarDias(
        somenteDia(hoje),
        frequencia == Frequencia.diaria ? 3 : 14,
      );
      var data = DateTime.parse(ultima.length == 7 ? '$ultima-01' : ultima);
      final pendentes = <String>[];
      for (var i = 0; i < _limiteDeOcorrencias; i++) {
        data = somarDias(data, passo);
        if (data.isAfter(limite)) break;
        pendentes.add(dataParaTexto(data));
      }
      return pendentes;
  }
}

/// Teto de contas criadas de uma vez numa repetição com fim.
const maximoDeRepeticoes = 120;

/// As [quantas] ocorrências depois de [ultima], sem olhar para hoje: é a
/// repetição com fim marcado, que nasce inteira.
List<String> proximasOcorrencias(
  Frequencia frequencia,
  String ultima,
  int quantas,
) {
  final data = DateTime.parse(ultima.length == 7 ? '$ultima-01' : ultima);
  return [
    for (var i = 1; i <= quantas; i++)
      switch (frequencia) {
        Frequencia.diaria => dataParaTexto(somarDias(data, i)),
        Frequencia.semanal => dataParaTexto(somarDias(data, 7 * i)),
        Frequencia.mensal => competenciaDe(DateTime(data.year, data.month + i)),
        Frequencia.anual => competenciaDe(DateTime(data.year + i, data.month)),
      },
  ];
}
