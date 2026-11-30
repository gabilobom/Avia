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
