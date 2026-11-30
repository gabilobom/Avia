import 'package:flutter/services.dart';

abstract interface class Aparelho {
  Future<String> textoDoPdf(Uint8List dados);

  Future<void> ocultarNaPrevia(bool ocultar);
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
}
