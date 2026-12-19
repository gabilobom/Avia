import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

/// O documento do Firestore aceita até 1 MB; a foto reduzida fica bem abaixo.
const tamanhoMaximoDaFoto = 700 * 1024;
const _ladoMaximo = 400.0;
const _esperaDoServidor = Duration(seconds: 20);

class FotoInvalida implements Exception {
  const FotoInvalida();
}

typedef EscolhedorDeFoto = Future<Uint8List?> Function({required bool camera});

/// A foto escolhida já reduzida, ou nulo quando a pessoa desiste.
Future<Uint8List?> escolherFotoNoAparelho({required bool camera}) async {
  final imagem = await ImagePicker().pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: _ladoMaximo,
    maxHeight: _ladoMaximo,
    imageQuality: 85,
  );
  if (imagem == null) return null;
  final dados = await imagem.readAsBytes();
  // Formato que o aparelho não sabe abrir não pode virar foto.
  try {
    (await ui.instantiateImageCodec(dados)).dispose();
  } catch (_) {
    throw const FotoInvalida();
  }
  return dados;
}

abstract interface class FotoNaNuvem {
  /// Só emite o que já foi gravado alguma vez; nulo é foto removida.
  Stream<Uint8List?> observar(String usuarioId);

  Future<void> gravar(String usuarioId, Uint8List? foto);
}

class FotoNoFirestore implements FotoNaNuvem {
  DocumentReference<Map<String, dynamic>> _documento(String usuarioId) =>
      FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuarioId)
          .collection('perfil')
          .doc('foto');

  @override
  Stream<Uint8List?> observar(String usuarioId) =>
      _documento(usuarioId)
          .snapshots()
          .where((retrato) => retrato.exists)
          .map((retrato) => (retrato.data()?['dados'] as Blob?)?.bytes);

  @override
  Future<void> gravar(String usuarioId, Uint8List? foto) =>
      _documento(usuarioId)
          .set({
            'dados': foto == null ? null : Blob(foto),
            '_em': FieldValue.serverTimestamp(),
          })
          .timeout(_esperaDoServidor);
}
