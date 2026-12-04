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

  @override
  Future<ConfigAvisos> build() async {
    final preferencias = await SharedPreferences.getInstance();
    const padrao = ConfigAvisos();
    return ConfigAvisos(
      ativos: preferencias.getBool(_ativos) ?? padrao.ativos,
      hora: preferencias.getInt(_hora) ?? padrao.hora,
      minuto: preferencias.getInt(_minuto) ?? padrao.minuto,
      diasAntes: preferencias.getInt(_diasAntes) ?? padrao.diasAntes,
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
    await preferencias.setStringList(_diasEscolhidos, [
      for (final dia in config.diasEscolhidos) '$dia',
    ]);
  }
}

final configAvisosProvider =
    AsyncNotifierProvider<ConfiguracaoDeAvisos, ConfigAvisos>(
      ConfiguracaoDeAvisos.new,
    );

final planoDeAvisosProvider = Provider<List<Aviso>?>((ref) {
  ref.watch(hojeProvider);
  final boletos = ref.watch(boletosProvider).value;
  final cobrancas = ref.watch(cobrancasProvider).value;
  final config = ref.watch(configAvisosProvider).value;
  final entradas = ref.watch(entradasProvider).value;
  final cartoes = ref.watch(cartoesProvider).value;
  if (boletos == null ||
      cobrancas == null ||
      config == null ||
      entradas == null ||
      cartoes == null) {
    return null;
  }
  return planejarAvisos(
    boletos: boletos,
    cobrancas: cobrancas,
    entradas: entradas,
    cartoes: cartoes,
    config: config,
    agora: ref.watch(agoraProvider)(),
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
