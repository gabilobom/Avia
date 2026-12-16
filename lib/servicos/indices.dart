import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/datas.dart';
import '../dominio/indices.dart';

abstract class FonteDeIndices {
  /// Taxas publicadas de [de] a [ate]. Vazio quando não há nada no período
  /// (fim de semana, por exemplo); erro de rede estoura.
  Future<Map<DateTime, double>> buscar(
    SerieDoBc serie,
    DateTime de,
    DateTime ate,
  );
}

/// API pública de séries do Banco Central, sem cadastro nem chave. Só vão a
/// série e o período: nada da pessoa nem dos investimentos dela.
class BancoCentral implements FonteDeIndices {
  BancoCentral({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  static const _espera = Duration(seconds: 20);

  /// A API recusa mais de 10 anos de série diária por consulta.
  static const _anosPorConsulta = 9;

  @override
  Future<Map<DateTime, double>> buscar(
    SerieDoBc serie,
    DateTime de,
    DateTime ate,
  ) async {
    final taxas = <DateTime, double>{};
    var inicio = de;
    while (!inicio.isAfter(ate)) {
      final limite = DateTime(
        inicio.year + _anosPorConsulta,
        inicio.month,
        inicio.day,
      );
      final fim = limite.isBefore(ate) ? limite : ate;
      final resposta = await _cliente
          .get(
            Uri.https(
              'api.bcb.gov.br',
              '/dados/serie/bcdata.sgs.${serie.codigo}/dados',
              {
                'formato': 'json',
                'dataInicial': formatarData(inicio),
                'dataFinal': formatarData(fim),
              },
            ),
          )
          .timeout(_espera);
      // "Value(s) not found": período sem nenhuma taxa publicada.
      final vazio =
          resposta.statusCode == 404 && resposta.body.contains('not found');
      if (!vazio) {
        if (resposta.statusCode != 200) {
          throw http.ClientException(
            'Banco Central respondeu ${resposta.statusCode}',
          );
        }
        taxas.addAll(lerTaxas(resposta.body));
      }
      inicio = somarDias(fim, 1);
    }
    return taxas;
  }
}

/// `[{"data":"01/12/2026","valor":"0.050788"}]`
Map<DateTime, double> lerTaxas(String json) => {
  for (final linha in jsonDecode(json) as List)
    _lerData((linha as Map)['data'] as String): double.parse(
      linha['valor'] as String,
    ),
};

DateTime _lerData(String texto) {
  final [dia, mes, ano] = texto.split('/').map(int.parse).toList();
  return DateTime(ano, mes, dia);
}
