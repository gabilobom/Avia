import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'google.dart';

class Usuario {
  const Usuario({required this.id, this.nome, this.email});

  final String id;
  final String? nome;
  final String? email;
}

class EntradaCancelada implements Exception {
  const EntradaCancelada();
}

/// Na confirmação a pessoa escolheu outra conta do Google.
class ContaDiferente implements Exception {
  const ContaDiferente();
}

abstract interface class Autenticacao {
  Stream<Usuario?> get mudancas;

  Future<void> entrar();

  Future<void> sair();

  /// Pede o login de novo, exigido pelo Google antes de excluir a conta.
  Future<void> confirmar();

  /// Apaga o login e sai. Só vale logo depois de [confirmar].
  Future<void> excluir();
}

class AutenticacaoGoogle implements Autenticacao {
  AutenticacaoGoogle();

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

  Future<OAuthCredential> _escolherConta() async {
    await googlePronto;
    final GoogleSignInAccount conta;
    try {
      conta = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (erro) {
      if (erro.code == GoogleSignInExceptionCode.canceled) {
        throw const EntradaCancelada();
      }
      rethrow;
    }
    return GoogleAuthProvider.credential(idToken: conta.authentication.idToken);
  }

  @override
  Future<void> entrar() async {
    await FirebaseAuth.instance.signInWithCredential(await _escolherConta());
  }

  @override
  Future<void> confirmar() async {
    final credencial = await _escolherConta();
    try {
      await FirebaseAuth.instance.currentUser!.reauthenticateWithCredential(
        credencial,
      );
    } on FirebaseAuthException catch (erro) {
      if (erro.code == 'user-mismatch') throw const ContaDiferente();
      rethrow;
    }
  }

  @override
  Future<void> excluir() async {
    await FirebaseAuth.instance.currentUser!.delete();
    try {
      // Tira também as permissões dadas ao Avia! na conta Google.
      await GoogleSignIn.instance.disconnect();
    } on Exception {
      // O login já foi apagado; isto é só limpeza.
    }
  }

  @override
  Future<void> sair() async {
    await googlePronto;
    await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
  }
}
