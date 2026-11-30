import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tabelas.dart';

export 'tabelas.dart' show QuemArca;

part 'banco.g.dart';

@DriftDatabase(
  tables: [
    Pessoas,
    Boletos,
    Compras,
    Parcelas,
    Cobrancas,
    Recebimentos,
    ChavesPix,
  ],
)
class Banco extends _$Banco {
  Banco(super.executor);

  Banco.noAparelho(String nome) : super(driftDatabase(name: nome));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(pessoas)
          .insert(PessoasCompanion.insert(nome: 'Eu', ehEu: const Value(true)));
    },
    onUpgrade: (m, de, _) async {
      if (de < 2) await m.createTable(chavesPix);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
