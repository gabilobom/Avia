import '../core/datas.dart';

const mesesAFrente = 1;
const _limiteDeMeses = 24;

DateTime _inicioDe(String competencia) => DateTime.parse('$competencia-01');

List<String> competenciasPendentes(String ultima, DateTime hoje) {
  final limite = DateTime(hoje.year, hoje.month + mesesAFrente);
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
