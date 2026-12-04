import 'package:flutter/services.dart';

abstract interface class Aparelho {
  Future<String> textoDoPdf(Uint8List dados);

  Future<void> ocultarNaPrevia(bool ocultar);

  Future<String> versao() async => '';

  Future<void> abrirAjusteDeBateria();

  Future<EstadoDosAvisos> estadoDosAvisos();

  Future<void> abrirCanalDeAvisos(String canal);
}

class EstadoDosAvisos {
  const EstadoDosAvisos({
    required this.naoPerturbe,
    required this.bateriaLivre,
  });

  final bool naoPerturbe;
  final bool bateriaLivre;
}

class PdfProtegido implements Exception {
  const PdfProtegido();
}

class AparelhoAndroid implements Aparelho {
  static const _canal = MethodChannel('avia/aparelho');

  @override
  Future<String> textoDoPdf(Uint8List dados) async {
    try {
      return await _canal.invokeMethod<String>('textoDoPdf', dados) ?? '';
    } on PlatformException catch (erro) {
      if (erro.code == 'protegido') throw const PdfProtegido();
      rethrow;
    }
  }

  @override
  Future<void> ocultarNaPrevia(bool ocultar) =>
      _canal.invokeMethod<void>('ocultarNaPrevia', ocultar);

  @override
  Future<String> versao() async =>
      await _canal.invokeMethod<String>('versao') ?? '';

  @override
  Future<void> abrirAjusteDeBateria() =>
      _canal.invokeMethod<void>('ajusteDeBateria');

  @override
  Future<EstadoDosAvisos> estadoDosAvisos() async {
    final dados = await _canal.invokeMapMethod<String, bool>('estadoDosAvisos');
    return EstadoDosAvisos(
      naoPerturbe: dados?['naoPerturbe'] ?? false,
      bateriaLivre: dados?['bateriaLivre'] ?? true,
    );
  }

  @override
  Future<void> abrirCanalDeAvisos(String canal) =>
      _canal.invokeMethod<void>('abrirCanalDeAvisos', canal);
}
