import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'backup.dart';

abstract interface class ArquivosDeBackup {
  Future<bool> compartilhar(String nome, String conteudo);

  Future<String?> escolher();

  Future<void> guardarCopia(String nome, String conteudo);

  /// Apaga os backups que o app deixou no próprio armazenamento.
  Future<void> apagarCopias();
}

const _tamanhoMaximo = 80 * 1024 * 1024;

class ArquivosDoAparelho implements ArquivosDeBackup {
  @override
  Future<bool> compartilhar(String nome, String conteudo) async {
    final pasta = await getTemporaryDirectory();
    final arquivo = await File('${pasta.path}/$nome').writeAsString(conteudo);
    final resultado = await SharePlus.instance.share(
      ShareParams(files: [XFile(arquivo.path, mimeType: 'application/json')]),
    );
    return resultado.status != ShareResultStatus.dismissed;
  }

  @override
  Future<String?> escolher() async {
    final arquivo = await FilePicker.pickFile();
    if (arquivo == null) return null;
    final bytes = await arquivo.readAsBytes();
    if (bytes.length > _tamanhoMaximo) {
      throw const BackupInvalido('Arquivo grande demais para um backup.');
    }
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw const BackupInvalido('Este arquivo não é um backup do Avia!.');
    }
  }

  @override
  Future<void> guardarCopia(String nome, String conteudo) async {
    final pasta = await getApplicationDocumentsDirectory();
    await File('${pasta.path}/$nome').writeAsString(conteudo, flush: true);
  }

  @override
  Future<void> apagarCopias() async {
    for (final pasta in [
      await getTemporaryDirectory(),
      await getApplicationDocumentsDirectory(),
    ]) {
      await for (final arquivo in pasta.list()) {
        final nome = arquivo.uri.pathSegments.last;
        if (arquivo is File &&
            (nome == 'antes-de-restaurar.json' ||
                (nome.startsWith('avia-backup-') && nome.endsWith('.json')))) {
          await arquivo.delete();
        }
      }
    }
  }
}
