import 'package:cloud_firestore/cloud_firestore.dart';

enum Acesso { dono, convidado, semConvite }

class Convidado {
  const Convidado({required this.email, required this.dono});

  final String email;
  final bool dono;
}

String? emailValido(String texto) {
  final email = texto.trim().toLowerCase();
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) ? email : null;
}

abstract interface class Convites {
  Future<Acesso> verificar(String email);

  Stream<List<Convidado>> convidados();

  Future<void> convidar(String email);

  Future<void> remover(String email);
}

class ConvitesDoFirestore implements Convites {
  CollectionReference<Map<String, dynamic>> get _colecao =>
      FirebaseFirestore.instance.collection('convidados');

  @override
  Future<Acesso> verificar(String email) async {
    final documento = await _colecao.doc(email.toLowerCase()).get();
    if (!documento.exists) return Acesso.semConvite;
    return documento.data()?['dono'] == true ? Acesso.dono : Acesso.convidado;
  }

  @override
  Stream<List<Convidado>> convidados() => _colecao.snapshots().map(
    (consulta) =>
        [
          for (final documento in consulta.docs)
            Convidado(
              email: documento.id,
              dono: documento.data()['dono'] == true,
            ),
        ]..sort((a, b) {
          if (a.dono != b.dono) return a.dono ? -1 : 1;
          return a.email.compareTo(b.email);
        }),
  );

  @override
  Future<void> convidar(String email) => _colecao.doc(email.toLowerCase()).set({
    'dono': false,
    'convidadoEm': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> remover(String email) =>
      _colecao.doc(email.toLowerCase()).delete();
}
