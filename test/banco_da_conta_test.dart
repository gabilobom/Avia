import 'package:avia/servicos/banco_da_conta.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'a primeira conta fica com os dados e as outras são separadas',
    () async {
      SharedPreferences.setMockInitialValues({});

      expect(await nomeDoBancoDaConta('u1'), 'avia');
      expect(await nomeDoBancoDaConta('u2'), 'avia_u2');
      expect(await nomeDoBancoDaConta('u1'), 'avia');
    },
  );
}
