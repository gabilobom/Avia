import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tabelas.dart';

export 'tabelas.dart' show QuemArca, TipoDeAnexo;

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
    Recorrencias,
    Categorias,
    Entradas,
    Anexos,
    Grupos,
    MembrosDeGrupo,
  ],
)
class Banco extends _$Banco {
  Banco(super.executor);

  Banco.noAparelho(String nome) : super(driftDatabase(name: nome));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(pessoas)
          .insert(PessoasCompanion.insert(nome: 'Eu', ehEu: const Value(true)));
    },
    onUpgrade: (m, de, _) async {
      if (de < 2) await m.createTable(chavesPix);
      if (de >= 2 && de < 4) {
        await m.addColumn(chavesPix, chavesPix.titular);
        await m.addColumn(chavesPix, chavesPix.cidade);
      }
      if (de < 4) {
        await m.createTable(categorias);
        await m.createTable(entradas);
        await m.createTable(anexos);
        await m.addColumn(boletos, boletos.categoriaId);
        await m.addColumn(compras, compras.categoriaId);
      }
      if (de < 5) {
        await m.createTable(grupos);
        await m.createTable(membrosDeGrupo);
        await m.addColumn(compras, compras.grupoId);
      }
      if (de < 3) {
        await m.createTable(recorrencias);
        await m.addColumn(boletos, boletos.recorrenciaId);
        await m.addColumn(boletos, boletos.competencia);
        await m.addColumn(compras, compras.ultimaCompetencia);
        await m.createIndex(boletoPorCompetencia);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
