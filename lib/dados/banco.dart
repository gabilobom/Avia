import '../servicos/sincronizacao.dart';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tabelas.dart';

export 'tabelas.dart'
    show
        Frequencia,
        Indexador,
        QuemArca,
        TipoDeAnexo,
        TipoDeEntrada,
        TipoDeInvestimento,
        Tributacao;

part 'banco.g.dart';

@DriftDatabase(
  tables: [
    Pessoas,
    Boletos,
    Compras,
    Parcelas,
    Cobrancas,
    Recebimentos,
    Transferencias,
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
    Investimentos,
    MovimentosDeInvestimento,
    ValoresDeInvestimento,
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
  int get schemaVersion => 21;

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
      if (de < 15) {
        if (de >= 13) {
          await m.addColumn(contasBancarias, contasBancarias.saldoInicial);
        }
        await m.addColumn(boletos, boletos.contaId);
        if (de >= 8) {
          await m.addColumn(cartoesDeCredito, cartoesDeCredito.contaId);
        }
        await m.addColumn(compras, compras.contaId);
        if (de >= 4) await m.addColumn(entradas, entradas.contaId);
        if (de >= 8) await _limparFaturas(this);
      }
      if (de < 16) {
        await m.createTable(transferencias);
        await m.addColumn(boletos, boletos.valorPago);
        await m.addColumn(recebimentos, recebimentos.contaId);
        if (de >= 6) {
          await m.addColumn(movimentosDeReserva, movimentosDeReserva.contaId);
        }
      }
      if (de < 17) {
        if (de >= 13) {
          await m.addColumn(contasBancarias, contasBancarias.principal);
        }
        if (de >= 8) {
          await m.addColumn(cartoesDeCredito, cartoesDeCredito.limite);
        }
      }
      if (de < 18) await m.addColumn(compras, compras.estornoDeId);
      if (de < 19) {
        await m.createTable(investimentos);
        await m.createTable(movimentosDeInvestimento);
      }
      if (de < 20) await m.createTable(valoresDeInvestimento);
      if (de < 21) await m.addColumn(boletos, boletos.mesDoOrcamento);
      if (de >= 19 && de < 21) {
        await m.addColumn(investimentos, investimentos.cor);
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await criarGatilhosDaNuvem(this);
    },
  );
}

/// Até o esquema 14 toda abertura do app criava uma fatura por cartão para o
/// mês atual e o seguinte, inclusive para cartões de outras pessoas. Isso
/// enchia a lista de contas com faturas vazias e cobrava do dono o cartão de
/// quem nem usa o app. Aqui as que ficaram para trás saem.
Future<void> _limparFaturas(Banco banco) async {
  await banco.customStatement(
    'DELETE FROM boletos WHERE cartao_id IS NOT NULL AND pago_em IS NULL '
    'AND (valor_centavos IS NULL OR cartao_id IN '
    '(SELECT id FROM cartoes_de_credito WHERE pessoa_id IS NOT NULL))',
  );
}
