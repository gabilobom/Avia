import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../servicos/foto_do_perfil.dart';
import 'envios.dart';
import 'extras.dart';
import 'provedores.dart';

final escolhedorDeFotoProvider = Provider<EscolhedorDeFoto>(
  (ref) => escolherFotoNoAparelho,
);

final fotoNaNuvemProvider = Provider<FotoNaNuvem>((ref) => FotoNoFirestore());

/// Foto de quem está na conta. Guardada no aparelho, separada por conta, e
/// copiada para a nuvem quando ela está ligada.
class FotoDoPerfil extends AsyncNotifier<Uint8List?> {
  String? _usuario;
  var _nuvemLigada = false;
  var _versao = 0;

  String _chave(String usuario) => 'foto_do_perfil_$usuario';

  String _pendente(String usuario) => 'foto_do_perfil_pendente_$usuario';

  @override
  Future<Uint8List?> build() async {
    final usuario = ref.watch(
      sessaoProvider.select((sessao) => sessao.value?.usuario.id),
    );
    final nuvemAtiva = ref.watch(nuvemAtivaProvider.future);
    final nuvem = ref.watch(fotoNaNuvemProvider);
    StreamSubscription<Uint8List?>? assinatura;
    var descartado = false;
    ref.onDispose(() {
      descartado = true;
      assinatura?.cancel();
    });
    _usuario = usuario;
    _nuvemLigada = false;
    if (usuario == null) return null;

    final preferencias = await SharedPreferences.getInstance();
    final ligada = await nuvemAtiva;
    if (descartado) return null;
    final salva = preferencias.getString(_chave(usuario));
    final foto = salva == null ? null : base64Decode(salva);
    _nuvemLigada = ligada;
    if (ligada) {
      if (preferencias.getBool(_pendente(usuario)) ?? false) {
        unawaited(_enviar(usuario, foto));
      }
      try {
        assinatura = nuvem
            .observar(usuario)
            .listen(
              (remota) => _receber(usuario, remota),
              // Sem nuvem, vale a foto guardada no aparelho.
              onError: (Object _) {},
            );
      } on Exception {
        // Idem.
      }
    }
    return foto;
  }

  Future<void> definir(Uint8List? foto) async {
    final usuario = _usuario;
    if (usuario == null) return;
    if (foto != null && (foto.isEmpty || foto.length > tamanhoMaximoDaFoto)) {
      throw const FotoInvalida();
    }
    _versao++;
    final preferencias = await SharedPreferences.getInstance();
    // Marcada antes, para a nuvem não devolver a foto antiga no meio.
    await preferencias.setBool(_pendente(usuario), true);
    await _guardar(usuario, foto);
    if (_usuario != usuario) return;
    state = AsyncData(foto);
    if (_nuvemLigada) unawaited(_enviar(usuario, foto));
  }

  Future<void> _guardar(String usuario, Uint8List? foto) async {
    final preferencias = await SharedPreferences.getInstance();
    if (foto == null) {
      await preferencias.remove(_chave(usuario));
    } else {
      await preferencias.setString(_chave(usuario), base64Encode(foto));
    }
  }

  Future<void> _enviar(String usuario, Uint8List? foto) async {
    final versao = _versao;
    try {
      final envios = ref.read(enviosProvider);
      if (envios.parados) return;
      final nuvem = ref.read(fotoNaNuvemProvider);
      await envios.enviar(() => nuvem.gravar(usuario, foto));
      if (versao != _versao) return;
      final preferencias = await SharedPreferences.getInstance();
      await preferencias.remove(_pendente(usuario));
    } on Exception {
      // Continua pendente e vai na próxima abertura do app.
    }
  }

  Future<void> _receber(String usuario, Uint8List? remota) async {
    // Espera a foto local carregar, para ela não passar por cima desta.
    await future;
    final preferencias = await SharedPreferences.getInstance();
    if (!ref.mounted || _usuario != usuario) return;
    // Troca feita aqui e ainda não enviada vence.
    if (preferencias.getBool(_pendente(usuario)) ?? false) return;
    if (listEquals(state.value, remota)) return;
    state = AsyncData(remota);
    await _guardar(usuario, remota);
  }
}

final fotoDoPerfilProvider = AsyncNotifierProvider<FotoDoPerfil, Uint8List?>(
  FotoDoPerfil.new,
);
