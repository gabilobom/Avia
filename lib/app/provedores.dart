import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/datas.dart';
import '../dados/banco.dart';
import '../dados/repositorio.dart';
import '../dominio/modelos.dart';

class ModoDoTema extends Notifier<ThemeMode> {
  static const _chave = 'tema';

  @override
  ThemeMode build() {
    _carregar();
    return ThemeMode.system;
  }

  Future<void> _carregar() async {
    final preferencias = await SharedPreferences.getInstance();
    final salvo = preferencias.getString(_chave);
    if (!ref.mounted || salvo == null) return;
    state = ThemeMode.values.asNameMap()[salvo] ?? ThemeMode.system;
  }

  Future<void> escolher(ThemeMode modo) async {
    state = modo;
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(_chave, modo.name);
  }
}

final modoDoTemaProvider = NotifierProvider<ModoDoTema, ThemeMode>(
  ModoDoTema.new,
);

final bancoProvider = Provider<Banco>((ref) {
  final banco = Banco();
  ref.onDispose(banco.close);
  return banco;
});

final repositorioProvider = Provider(
  (ref) => Repositorio(ref.watch(bancoProvider)),
);

class Hoje extends Notifier<DateTime> {
  @override
  DateTime build() => somenteDia(DateTime.now());

  void atualizar() => state = somenteDia(DateTime.now());
}

final hojeProvider = NotifierProvider<Hoje, DateTime>(Hoje.new);

final pessoasProvider = StreamProvider<List<Pessoa>>(
  (ref) => ref.watch(repositorioProvider).observarPessoas(),
);

final boletosProvider = StreamProvider<List<BoletoDetalhado>>(
  (ref) => ref.watch(repositorioProvider).observarBoletos(),
);

final chavesPixProvider = StreamProvider<List<ChavePix>>(
  (ref) => ref.watch(repositorioProvider).observarChaves(),
);

final abrirLinkProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (link) => launchUrl(link, mode: LaunchMode.externalApplication),
);

final cobrancasProvider = StreamProvider<List<CobrancaDetalhada>>(
  (ref) => ref.watch(repositorioProvider).observarCobrancas(),
);
