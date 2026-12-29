import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/datas.dart';
import '../dados/banco.dart';
import '../dominio/indices.dart';
import '../dominio/investimentos.dart';
import '../servicos/indices.dart';
import 'provedores.dart';
import 'rotina.dart';

final fonteDeIndicesProvider = Provider<FonteDeIndices>(
  (ref) => BancoCentral(),
);

/// Desde quando cada série é necessária, pelo investimento mais antigo que a
/// usa. Começa sempre em 1º de janeiro: assim a consulta não revela a data
/// exata da aplicação, e um investimento novo no ano não rebaixa tudo.
Map<SerieDoBc, DateTime> seriesNecessarias(
  Iterable<Investimento> investimentos,
  Iterable<MovimentoDeInvestimento> movimentos,
) {
  final desde = <SerieDoBc, DateTime>{};
  for (final i in investimentos) {
    final serie = serieDoIndexador(i.indexador);
    if (serie == null || i.taxa == null) continue;
    for (final data in [
      i.aplicadoEm,
      for (final m in movimentos)
        if (m.investimentoId == i.id) m.data,
    ]) {
      final inicio = DateTime(data.year);
      final atual = desde[serie];
      if (atual == null || inicio.isBefore(atual)) desde[serie] = inicio;
    }
  }
  return desde;
}

/// Se a série diária já tem a taxa do último dia útil. A taxa de um dia só é
/// publicada depois que ele acaba: quem abriu o app cedo ficaria com um dia de
/// rendimento a menos até o dia seguinte.
bool taxasEmDia(SerieDoBc serie, DateTime? ultima, DateTime hoje) {
  if (serie == SerieDoBc.ipca) return true;
  var util = somarDias(hoje, -1);
  while (util.weekday > DateTime.friday) {
    util = somarDias(util, -1);
  }
  return ultima != null && !ultima.isBefore(util);
}

/// Espera entre duas consultas no mesmo dia, enquanto a taxa não sai. No
/// feriado ela não sai nunca.
const esperaPelaTaxa = Duration(hours: 1);

/// Fora do notificador, que é recriado a cada mudança nos investimentos.
final _tentativasProvider = Provider((_) => <SerieDoBc, DateTime>{});

/// CDI, Selic e IPCA do Banco Central. Só busca a série que algum
/// investimento usa, uma vez por dia (de hora em hora enquanto falta a taxa do
/// último dia útil), e guarda no aparelho: sem internet vale o que já foi
/// baixado.
class IndicesDoApp extends AsyncNotifier<Indices> {
  static String _chave(SerieDoBc serie) => 'indice_${serie.name}';

  @override
  Future<Indices> build() async {
    final hoje = ref.watch(hojeProvider);
    final fonte = ref.watch(fonteDeIndicesProvider);
    final tentativas = ref.watch(_tentativasProvider);
    final necessarias = seriesNecessarias(
      ref.watch(investimentosProvider).value ?? const [],
      ref.watch(movimentosDeInvestimentoProvider).value ?? const [],
    );
    if (necessarias.isEmpty) return const {};
    final preferencias = await SharedPreferences.getInstance();
    final guardadas = {
      for (final serie in necessarias.keys)
        serie: _ler(preferencias.getString(_chave(serie))),
    };
    final indices = <SerieDoBc, SerieDeTaxas>{
      for (final MapEntry(:key, :value) in guardadas.entries)
        key: ?value?.serie,
    };
    // Mostra já o que está no aparelho, sem esperar a internet.
    if (indices.isNotEmpty && ref.mounted) state = AsyncData({...indices});
    for (final MapEntry(key: serie, value: desde) in necessarias.entries) {
      final guardada = guardadas[serie];
      final cobre = guardada != null && !desde.isBefore(guardada.serie.desde);
      if (cobre && guardada.consultada == hoje) {
        final agora = ref.read(agoraProvider)();
        final tentativa = tentativas[serie];
        if (taxasEmDia(serie, guardada.serie.ultimoDia, hoje) ||
            (tentativa != null &&
                agora.difference(tentativa) < esperaPelaTaxa)) {
          continue;
        }
      }
      tentativas[serie] = ref.read(agoraProvider)();
      try {
        // Com a série já guardada, só o que falta desde a última taxa.
        final novas = await fonte.buscar(
          serie,
          cobre ? guardada.serie.ultimoDia ?? desde : desde,
          hoje,
        );
        final completa = SerieDeTaxas(
          desde: cobre ? guardada.serie.desde : desde,
          taxas: {if (cobre) ...guardada.serie.taxas, ...novas},
        );
        indices[serie] = completa;
        await preferencias.setString(_chave(serie), _escrever(completa, hoje));
      } catch (erro) {
        // Sem internet ou Banco Central fora do ar: segue com o que tem.
        debugPrint('Falha ao buscar ${serie.name}: $erro');
      }
    }
    return indices;
  }

  static String _escrever(SerieDeTaxas serie, DateTime consultada) =>
      jsonEncode({
        'desde': dataParaTexto(serie.desde),
        'consultada': dataParaTexto(consultada),
        'taxas': {
          for (final MapEntry(:key, :value) in serie.taxas.entries)
            dataParaTexto(key): value,
        },
      });

  static ({SerieDeTaxas serie, DateTime consultada})? _ler(String? texto) {
    if (texto == null) return null;
    try {
      final dados = jsonDecode(texto) as Map<String, dynamic>;
      return (
        serie: SerieDeTaxas(
          desde: DateTime.parse(dados['desde'] as String),
          taxas: {
            for (final MapEntry(:key, :value)
                in (dados['taxas'] as Map<String, dynamic>).entries)
              DateTime.parse(key): (value as num).toDouble(),
          },
        ),
        consultada: DateTime.parse(dados['consultada'] as String),
      );
    } catch (_) {
      return null;
    }
  }
}

final indicesProvider = AsyncNotifierProvider<IndicesDoApp, Indices>(
  IndicesDoApp.new,
);

/// Quanto cada investimento vale hoje, de todas as pessoas.
final posicoesProvider = Provider<List<PosicaoDoInvestimento>>((ref) {
  final movimentos =
      ref.watch(movimentosDeInvestimentoProvider).value ??
      const <MovimentoDeInvestimento>[];
  final indices = ref.watch(indicesProvider).value ?? const {};
  final hoje = ref.watch(hojeProvider);
  return [
    for (final i
        in ref.watch(investimentosProvider).value ?? const <Investimento>[])
      posicaoDoInvestimento(i, movimentos, hoje, indices: indices),
  ];
});
