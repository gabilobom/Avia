import 'package:avia/dados/banco.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'esquemas/schema.dart';

void main() {
  final verificador = SchemaVerifier(GeneratedHelper());

  test('atualiza da versão 1 para a 2 sem perder dados', () async {
    final conexao = await verificador.schemaAt(1);
    conexao.rawDatabase
      ..execute("INSERT INTO pessoas (nome, eh_eu) VALUES ('Eu', 1)")
      ..execute(
        'INSERT INTO boletos (descricao, vencimento, quem_arca) '
        "VALUES ('Água', '2026-12-05', 'familia')",
      );

    final banco = Banco(conexao.newConnection());
    await verificador.migrateAndValidate(banco, 2);

    expect((await banco.select(banco.boletos).getSingle()).descricao, 'Água');
    expect(await banco.select(banco.pessoas).get(), hasLength(1));
    expect(await banco.select(banco.chavesPix).get(), isEmpty);
    await banco.close();
  });
}
