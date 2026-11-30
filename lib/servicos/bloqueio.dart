import 'package:local_auth/local_auth.dart';

abstract interface class Bloqueio {
  Future<bool> disponivel();

  Future<bool> autenticar();
}

class BloqueioDoAparelho implements Bloqueio {
  final _local = LocalAuthentication();

  @override
  Future<bool> disponivel() => _local.isDeviceSupported();

  @override
  Future<bool> autenticar() async {
    try {
      return await _local.authenticate(
        localizedReason: 'Confirme que é você para abrir o Avia!',
        persistAcrossBackgrounding: true,
      );
    } on Exception {
      return false;
    }
  }
}
