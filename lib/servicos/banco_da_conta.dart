import 'package:shared_preferences/shared_preferences.dart';

const bancoPrincipal = 'avia';
const _chaveDoDono = 'dono_do_banco_principal';

Future<String> nomeDoBancoDaConta(String usuarioId) async {
  final preferencias = await SharedPreferences.getInstance();
  var dono = preferencias.getString(_chaveDoDono);
  if (dono == null) {
    await preferencias.setString(_chaveDoDono, usuarioId);
    dono = usuarioId;
  }
  return dono == usuarioId ? bancoPrincipal : '${bancoPrincipal}_$usuarioId';
}

/// Depois de excluir a conta, o banco principal não passa para a próxima que
/// entrar: ela pode já ter o dela, e ele deixaria de ser aberto.
Future<void> aposentarBancoDaConta(String usuarioId) async {
  final preferencias = await SharedPreferences.getInstance();
  if (preferencias.getString(_chaveDoDono) == usuarioId) {
    await preferencias.setString(_chaveDoDono, 'conta_excluida');
  }
}
