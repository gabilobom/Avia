import '../servicos/sincronizacao.dart';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tabelas.dart';

export 'tabelas.dart' show Frequencia, QuemArca, TipoDeAnexo, TipoDeEntrada;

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
    MembrosDoGrupo,
    Reservas,
    MovimentosDeReserva,
    PagamentosDeGrupo,
    PartesDePagamento,
    CartoesDeCredito,
    ContasBancarias,
    FilaDeEnvio,
  ],
)
class Banco extends _$Banco {
  Banco(super.executor);

  Banco.noAparelho(String nome)
    : super(
        driftDatabase(
          name: nome,
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 14;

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
        await m.createTable(membrosDoGrupo);
        await m.addColumn(compras, compras.grupoId);
      }
      if (de >= 4 && de < 6) {
        await m.addColumn(entradas, entradas.tipo);
        await m.addColumn(entradas, entradas.repetir);
        await m.addColumn(entradas, entradas.ultimaCompetencia);
        await m.addColumn(entradas, entradas.serieId);
        await m.addColumn(categorias, categorias.limiteMensal);
      }
      if (de < 6) {
        await m.createTable(reservas);
        await m.createTable(movimentosDeReserva);
        await m.createTable(pagamentosDeGrupo);
        await m.createTable(partesDePagamento);
      }
      if (de < 3) {
        await m.createTable(recorrencias);
        await m.addColumn(boletos, boletos.recorrenciaId);
        await m.addColumn(boletos, boletos.competencia);
        await m.addColumn(compras, compras.ultimaCompetencia);
        await m.createIndex(boletoPorCompetencia);
      }
      if (de < 7) await m.addColumn(boletos, boletos.chavePix);
      if (de >= 5 && de < 7) {
        await m.addColumn(grupos, grupos.encerradoEm);
      }
      if (de < 8) {
        await m.createTable(cartoesDeCredito);
        await m.addColumn(compras, compras.cartaoId);
        await m.addColumn(boletos, boletos.cartaoId);
        await m.addColumn(boletos, boletos.valorDigitado);
        await m.createIndex(faturaPorCompetencia);
      }
      if (de >= 4 && de < 8) {
        await m.addColumn(categorias, categorias.cor);
      }
      if (de < 9) await m.createTable(filaDeEnvio);
      if (de < 10) await m.addColumn(pessoas, pessoas.chavePix);
      if (de >= 3 && de < 10) {
        await m.addColumn(recorrencias, recorrencias.frequencia);
      }
      if (de >= 4 && de < 10) {
        await m.addColumn(entradas, entradas.frequencia);
      }
      if (de >= 4 && de < 11) {
        await m.addColumn(entradas, entradas.recebidoEm);
        await customStatement(
          "UPDATE entradas SET recebido_em = data "
          "WHERE data < date('now', 'localtime')",
        );
      }
      if (de < 12) await m.addColumn(pessoas, pessoas.email);
      if (de < 13) {
        await m.createTable(contasBancarias);
        if (de >= 8) {
          await m.addColumn(cartoesDeCredito, cartoesDeCredito.pessoaId);
        }
      } else if (de < 14) {
        await m.addColumn(contasBancarias, contasBancarias.tipo);
        await m.addColumn(contasBancarias, contasBancarias.empresa);
        await m.addColumn(contasBancarias, contasBancarias.documento);
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await criarGatilhosDaNuvem(this);
    },
  );
}
