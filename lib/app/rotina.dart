import '../servicos/web.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/avisos.dart';
import '../servicos/arquivos.dart';
import '../servicos/avisos.dart';
import 'provedores.dart';

final avisosProvider = Provider<Avisos>(
  (ref) => kIsWeb ? AvisosDaWeb() : AvisosDoAparelho(),
);

final arquivosProvider = Provider<ArquivosDeBackup>(
  (ref) => kIsWeb ? ArquivosDaWeb() : ArquivosDoAparelho(),
);

final agoraProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class ConfiguracaoDeAvisos extends AsyncNotifier<ConfigAvisos> {
  static const _ativos = 'avisos_ativos';
  static const _hora = 'avisos_hora';
  static const _minuto = 'avisos_minuto';
  static const _diasAntes = 'avisos_dias_antes';
  static const _diasEscolhidos = 'avisos_dias_escolhidos';
  static const _repetir = 'avisos_repetir_horas';
  static const _insistir = 'avisos_insistir';

  @override
  Future<ConfigAvisos> build() async {
    final preferencias = await SharedPreferences.getInstance();
    const padrao = ConfigAvisos();
    return ConfigAvisos(
      ativos: preferencias.getBool(_ativos) ?? padrao.ativos,
      hora: preferencias.getInt(_hora) ?? padrao.hora,
      minuto: preferencias.getInt(_minuto) ?? padrao.minuto,
      diasAntes: preferencias.getInt(_diasAntes) ?? padrao.diasAntes,
      repetirACadaHoras:
          preferencias.getInt(_repetir) ?? padrao.repetirACadaHoras,
      insistir: preferencias.getBool(_insistir) ?? padrao.insistir,
      diasEscolhidos: [
        for (final dia
            in preferencias.getStringList(_diasEscolhidos) ?? const <String>[])
          ?int.tryParse(dia),
      ],
    );
  }

  Future<void> salvar(ConfigAvisos config) async {
    state = AsyncData(config);
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setBool(_ativos, config.ativos);
    await preferencias.setInt(_hora, config.hora);
    await preferencias.setInt(_minuto, config.minuto);
    await preferencias.setInt(_diasAntes, config.diasAntes);
    await preferencias.setInt(_repetir, config.repetirACadaHoras);
    await preferencias.setBool(_insistir, config.insistir);
    await preferencias.setStringList(_diasEscolhidos, [
      for (final dia in config.diasEscolhidos) '$dia',
    ]);
  }
}

final configAvisosProvider =
    AsyncNotifierProvider<ConfiguracaoDeAvisos, ConfigAvisos>(
      ConfiguracaoDeAvisos.new,
    );

/// Lembretes que a pessoa adiou pelo próprio aviso: item (`boleto:12`) e a hora
/// em que deve tocar de novo. Fica no aparelho, não no banco: adiar é uma
/// decisão deste celular e não deve aparecer nos outros.
class AvisosAdiados extends AsyncNotifier<Map<String, DateTime>> {
  static const _chave = 'avisos_adiados';

  @override
  Future<Map<String, DateTime>> build() async {
    final preferencias = await SharedPreferences.getInstance();
    return _ler(preferencias.getStringList(_chave) ?? const []);
  }

  static Map<String, DateTime> _ler(List<String> linhas) {
    final adiados = <String, DateTime>{};
    for (final linha in linhas) {
      final corte = linha.lastIndexOf('|');
      if (corte <= 0) continue;
      final quando = DateTime.tryParse(linha.substring(corte + 1));
      if (quando != null) adiados[linha.substring(0, corte)] = quando;
    }
    return adiados;
  }

  Future<void> _gravar(Map<String, DateTime> adiados) async {
    state = AsyncData(adiados);
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setStringList(_chave, [
      for (final MapEntry(key: item, value: quando) in adiados.entries)
        '$item|${quando.toIso8601String()}',
    ]);
  }

  /// Adia o [item] até [quando]. Adiar de novo troca a hora anterior, e o que
  /// já tocou sai da lista para ela não crescer para sempre.
  Future<void> adiar(String item, DateTime quando, DateTime agora) async {
    final atuais = await future;
    await _gravar({
      for (final MapEntry(key: chave, value: hora) in atuais.entries)
        if (hora.isAfter(agora) && chave != item) chave: hora,
      item: quando,
    });
  }

  Future<void> cancelar(String item) async {
    final atuais = await future;
    if (!atuais.containsKey(item)) return;
    await _gravar({
      for (final MapEntry(key: chave, value: hora) in atuais.entries)
        if (chave != item) chave: hora,
    });
  }
}

final avisosAdiadosProvider =
    AsyncNotifierProvider<AvisosAdiados, Map<String, DateTime>>(
      AvisosAdiados.new,
    );

final planoDeAvisosProvider = Provider<List<Aviso>?>((ref) {
  ref.watch(hojeProvider);
  final boletos = ref.watch(boletosProvider).value;
  final cobrancas = ref.watch(cobrancasProvider).value;
  final config = ref.watch(configAvisosProvider).value;
  final entradas = ref.watch(entradasProvider).value;
  final cartoes = ref.watch(cartoesProvider).value;
  final adiados = ref.watch(avisosAdiadosProvider).value;
  if (boletos == null ||
      cobrancas == null ||
      config == null ||
      entradas == null ||
      cartoes == null ||
      adiados == null) {
    return null;
  }
  return planejarAvisos(
    boletos: boletos,
    cobrancas: cobrancas,
    entradas: entradas,
    cartoes: cartoes,
    investimentos: ref.watch(investimentosProvider).value ?? const [],
    movimentosDeInvestimento:
        ref.watch(movimentosDeInvestimentoProvider).value ?? const [],
    config: config,
    agora: ref.watch(agoraProvider)(),
    adiados: adiados,
  );
});

class UltimoBackup extends AsyncNotifier<DateTime?> {
  String get _chave => 'backup_${ref.read(bancoNomeProvider)}';

  @override
  Future<DateTime?> build() async {
    ref.watch(bancoNomeProvider);
    final preferencias = await SharedPreferences.getInstance();
    final salvo = preferencias.getString(_chave);
    return salvo == null ? null : DateTime.tryParse(salvo);
  }

  Future<void> registrar(DateTime quando) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(_chave, quando.toIso8601String());
    state = AsyncData(quando);
  }
}

final ultimoBackupProvider = AsyncNotifierProvider<UltimoBackup, DateTime?>(
  UltimoBackup.new,
);

const diasParaLembrarDoBackup = 7;
