import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'provedores.dart';

/// Tudo que grava na nuvem passa por aqui. Enquanto a conta é excluída nada
/// novo começa, senão um envio atrasado recriaria o que acabou de ser apagado.
class Envios {
  Envios(this._ref);

  final Ref _ref;
  final _emAndamento = <Future<void>>{};
  String? _excluida;

  /// Vale só para a conta excluída: quem entrar depois envia normalmente.
  bool get parados =>
      _excluida != null &&
      _ref.read(sessaoProvider).value?.usuario.id == _excluida;

  Future<void> enviar(Future<void> Function() tarefa) async {
    if (parados) return;
    final envio = tarefa();
    _emAndamento.add(envio);
    try {
      await envio;
    } finally {
      _emAndamento.remove(envio);
    }
  }

  Future<void> parar(String usuarioId) async {
    _excluida = usuarioId;
    await Future.wait([
      for (final envio in _emAndamento.toList())
        envio.catchError((Object _) {}),
    ]);
  }

  void liberar() => _excluida = null;
}

final enviosProvider = Provider<Envios>(Envios.new);
