import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Usuario {
  const Usuario({required this.id, this.nome, this.email});

  final String id;
  final String? nome;
  final String? email;
}

class EntradaCancelada implements Exception {
  const EntradaCancelada();
}

abstract interface class Autenticacao {
  Stream<Usuario?> get mudancas;

  Future<void> entrar();

  Future<void> sair();
}

class AutenticacaoGoogle implements Autenticacao {
  AutenticacaoGoogle();

  late final Future<void> _preparo = GoogleSignIn.instance.initialize();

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
    await _preparo;
    final GoogleSignInAccount conta;
    try {
      conta = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (erro) {
      if (erro.code == GoogleSignInExceptionCode.canceled) {
        throw const EntradaCancelada();
      }
      rethrow;
    }
    await FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(idToken: conta.authentication.idToken),
    );
  }

  @override
  Future<void> sair() async {
    await _preparo;
    await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
  }
}
