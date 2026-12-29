import 'package:avia/dados/banco.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'esquemas/schema.dart';

void main() {
  final verificador = SchemaVerifier(GeneratedHelper());

  for (final versao in [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
  ]) {
    test('atualiza da versão $versao para a 21 sem perder dados', () async {
      final conexao = await verificador.schemaAt(versao);
      conexao.rawDatabase
        ..execute("INSERT INTO pessoas (nome, eh_eu) VALUES ('Eu', 1)")
        ..execute(
          'INSERT INTO boletos (descricao, vencimento, quem_arca) '
          "VALUES ('Água', '2026-12-05', 'familia')",
        )
        ..execute(
          'INSERT INTO compras (descricao, data_compra, valor_total) '
          "VALUES ('Mercado', '2026-11-01', 100)",
        );

      final banco = Banco(conexao.newConnection());
      await verificador.migrateAndValidate(banco, 21);

      final boleto = await banco.select(banco.boletos).getSingle();
      expect(boleto.descricao, 'Água');
      expect(boleto.recorrenciaId, isNull);
      expect((await banco.select(banco.compras).getSingle()).valorTotal, 100);
      expect(await banco.select(banco.pessoas).get(), hasLength(1));
      expect(await banco.select(banco.recorrencias).get(), isEmpty);
      expect(await banco.select(banco.contasBancarias).get(), isEmpty);
      await banco.close();
    });
  }
}
