import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';

import '../dominio/avisos.dart';
import 'aparelho.dart';
import 'arquivos.dart';
import 'autenticacao.dart';
import 'avisos.dart';
import 'backup.dart';
import 'bloqueio.dart';
import 'compartilhados.dart';
import 'widget_da_tela.dart';

class SemLeituraDePdf implements Exception {
  const SemLeituraDePdf();
}

class AvisosDaWeb implements Avisos {
  @override
  Stream<String> get acoes => const Stream.empty();

  @override
  Future<void> cancelar() async {}

  @override
  Future<bool> pedirPermissao() async => false;

  @override
  Future<void> reagendar(List<Aviso> avisos) async {}

  @override
  Future<void> testar() async {}

  @override
  Future<void> testarEm(Duration atraso) async {}

  @override
  Future<bool> notificacoesLiberadas() async => false;

  @override
  Future<bool> alarmeExatoLiberado() async => false;

  @override
  Future<void> pedirAlarmeExato() async {}
}

class AparelhoDaWeb implements Aparelho {
  @override
  Future<void> ocultarNaPrevia(bool ocultar) async {}

  @override
  Future<String> textoDoPdf(Uint8List dados) =>
      Future.error(const SemLeituraDePdf());

  @override
  Future<String> versao() async => '';

  @override
  Future<void> abrirAjusteDeBateria() async {}

  @override
  Future<EstadoDosAvisos> estadoDosAvisos() async =>
      const EstadoDosAvisos(naoPerturbe: false, bateriaLivre: true);

  @override
  Future<void> abrirCanalDeAvisos(String canal) async {}
}

class BloqueioDaWeb implements Bloqueio {
  @override
  Future<bool> autenticar() async => true;

  @override
  Future<bool> disponivel() async => false;
}

class CompartilhadosDaWeb implements Compartilhados {
  @override
  Stream<ItemRecebido> receber() => const Stream.empty();
}

class WidgetDaWeb implements WidgetDaTela {
  @override
  Stream<void> get pedidosDeGasto => const Stream.empty();

  @override
  Future<bool> fixar() async => false;

  @override
  Future<void> atualizar({
    required String titulo,
    required String detalhe,
  }) async {}
}

const _tamanhoMaximo = 80 * 1024 * 1024;

class ArquivosDaWeb implements ArquivosDeBackup {
  @override
  Future<bool> compartilhar(String nome, String conteudo) async {
    final resultado = await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(conteudo),
            name: nome,
            mimeType: 'application/json',
          ),
        ],
        fileNameOverrides: [nome],
      ),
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
  Future<void> guardarCopia(String nome, String conteudo) async {}

  @override
  Future<void> apagarCopias() async {}
}

class AutenticacaoDaWeb implements Autenticacao {
  @override
  Stream<Usuario?> get mudancas => FirebaseAuth.instance.authStateChanges().map(
    (usuario) => usuario == null
        ? null
        : Usuario(
            id: usuario.uid,
            nome: usuario.displayName,
            email: usuario.email,
          ),
  );

  @override
  Future<void> entrar() async {
    try {
      await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    } on FirebaseAuthException catch (erro) {
      if (erro.code == 'popup-closed-by-user' ||
          erro.code == 'cancelled-popup-request') {
        throw const EntradaCancelada();
      }
      rethrow;
    }
  }

  @override
  Future<void> sair() => FirebaseAuth.instance.signOut();

  @override
  Future<void> confirmar() async {
    try {
      await FirebaseAuth.instance.currentUser!.reauthenticateWithPopup(
        GoogleAuthProvider(),
      );
    } on FirebaseAuthException catch (erro) {
      if (erro.code == 'popup-closed-by-user' ||
          erro.code == 'cancelled-popup-request') {
        throw const EntradaCancelada();
      }
      if (erro.code == 'user-mismatch') throw const ContaDiferente();
      rethrow;
    }
  }

  @override
  Future<void> excluir() => FirebaseAuth.instance.currentUser!.delete();
}
