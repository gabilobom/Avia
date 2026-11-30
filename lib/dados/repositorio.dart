import 'package:drift/drift.dart';

import '../core/datas.dart';
import '../dominio/modelos.dart';
import 'banco.dart';

class DadosCobranca {
  const DadosCobranca({
    required this.descricao,
    required this.valor,
    required this.pessoaId,
    required this.dataCompra,
    required this.vencimento,
  });

  final String descricao;
  final int valor;
  final int pessoaId;
  final DateTime dataCompra;
  final DateTime vencimento;
}

class Repositorio {
  const Repositorio(this.banco);

  final Banco banco;

  Stream<List<Pessoa>> observarPessoas() =>
      (banco.select(banco.pessoas)..orderBy([
            (p) => OrderingTerm.desc(p.ehEu),
            (p) => OrderingTerm.asc(p.nome.lower()),
          ]))
          .watch();

  Future<void> salvarPessoa({
    int? id,
    required String nome,
    String? telefone,
  }) async {
    final dados = PessoasCompanion(
      nome: Value(nome),
      telefone: Value(telefone),
      ativo: const Value(true),
    );
    if (id == null) {
      await banco.into(banco.pessoas).insert(dados);
    } else {
      await (banco.update(
        banco.pessoas,
      )..where((p) => p.id.equals(id))).write(dados);
    }
  }

  Future<void> removerPessoa(int id) => banco.transaction(() async {
    final boleto =
        await (banco.select(banco.boletos)
              ..where((b) => b.responsavelId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final cobranca =
        await (banco.select(banco.cobrancas)
              ..where((c) => c.pessoaId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final alvo = banco.pessoas;
    if (boleto == null && cobranca == null) {
      await (banco.delete(
        alvo,
      )..where((p) => p.id.equals(id) & p.ehEu.equals(false))).go();
    } else {
      await (banco.update(alvo)
            ..where((p) => p.id.equals(id) & p.ehEu.equals(false)))
          .write(const PessoasCompanion(ativo: Value(false)));
    }
  });

  Stream<List<BoletoDetalhado>> observarBoletos() {
    final consulta = banco.select(banco.boletos).join([
      leftOuterJoin(
        banco.pessoas,
        banco.pessoas.id.equalsExp(banco.boletos.responsavelId),
      ),
    ])..orderBy([OrderingTerm.asc(banco.boletos.vencimento)]);
    return consulta.watch().map(
      (linhas) => [
        for (final linha in linhas)
          BoletoDetalhado(
            boleto: linha.readTable(banco.boletos),
            responsavel: linha.readTableOrNull(banco.pessoas),
          ),
      ],
    );
  }

  Future<void> salvarBoleto(BoletosCompanion dados, {int? id}) async {
    if (id == null) {
      await banco.into(banco.boletos).insert(dados);
    } else {
      await (banco.update(
        banco.boletos,
      )..where((b) => b.id.equals(id))).write(dados);
    }
  }

  Future<void> definirPagamento(int boletoId, DateTime? pagoEm) =>
      (banco.update(banco.boletos)..where((b) => b.id.equals(boletoId))).write(
        BoletosCompanion(pagoEm: Value(pagoEm)),
      );

  Future<void> excluirBoleto(int id) =>
      (banco.delete(banco.boletos)..where((b) => b.id.equals(id))).go();

  Stream<List<CobrancaDetalhada>> observarCobrancas() {
    final recebido = banco.recebimentos.valor.sum();
    final consulta =
        banco.select(banco.cobrancas).join([
            innerJoin(
              banco.parcelas,
              banco.parcelas.id.equalsExp(banco.cobrancas.parcelaId),
            ),
            innerJoin(
              banco.compras,
              banco.compras.id.equalsExp(banco.parcelas.compraId),
            ),
            innerJoin(
              banco.pessoas,
              banco.pessoas.id.equalsExp(banco.cobrancas.pessoaId),
            ),
            leftOuterJoin(
              banco.recebimentos,
              banco.recebimentos.cobrancaId.equalsExp(banco.cobrancas.id),
              useColumns: false,
            ),
          ])
          ..addColumns([recebido])
          ..groupBy([banco.cobrancas.id])
          ..orderBy([OrderingTerm.asc(banco.cobrancas.vencimento)]);
    return consulta.watch().map(
      (linhas) => [
        for (final linha in linhas)
          CobrancaDetalhada(
            cobranca: linha.readTable(banco.cobrancas),
            compra: linha.readTable(banco.compras),
            pessoa: linha.readTable(banco.pessoas),
            recebido: linha.read(recebido) ?? 0,
          ),
      ],
    );
  }

  Future<void> criarCobranca(DadosCobranca dados) =>
      banco.transaction(() async {
        final compraId = await banco
            .into(banco.compras)
            .insert(
              ComprasCompanion.insert(
                descricao: dados.descricao,
                dataCompra: dados.dataCompra,
                valorTotal: dados.valor,
              ),
            );
        final parcelaId = await banco
            .into(banco.parcelas)
            .insert(
              ParcelasCompanion.insert(
                compraId: compraId,
                numero: 1,
                competencia: competenciaDe(dados.vencimento),
                valor: dados.valor,
              ),
            );
        await banco
            .into(banco.cobrancas)
            .insert(
              CobrancasCompanion.insert(
                parcelaId: parcelaId,
                pessoaId: dados.pessoaId,
                valor: dados.valor,
                vencimento: dados.vencimento,
              ),
            );
      });

  Future<void> atualizarCobranca(
    CobrancaDetalhada atual,
    DadosCobranca dados,
  ) => banco.transaction(() async {
    await (banco.update(
      banco.compras,
    )..where((c) => c.id.equals(atual.compra.id))).write(
      ComprasCompanion(
        descricao: Value(dados.descricao),
        dataCompra: Value(dados.dataCompra),
        valorTotal: Value(dados.valor),
      ),
    );
    await (banco.update(
      banco.parcelas,
    )..where((p) => p.id.equals(atual.cobranca.parcelaId))).write(
      ParcelasCompanion(
        valor: Value(dados.valor),
        competencia: Value(competenciaDe(dados.vencimento)),
      ),
    );
    await (banco.update(
      banco.cobrancas,
    )..where((c) => c.id.equals(atual.cobranca.id))).write(
      CobrancasCompanion(
        pessoaId: Value(dados.pessoaId),
        valor: Value(dados.valor),
        vencimento: Value(dados.vencimento),
      ),
    );
  });

  Future<void> receberSaldo(int cobrancaId, DateTime data) =>
      banco.transaction(() async {
        final cobranca = await (banco.select(
          banco.cobrancas,
        )..where((c) => c.id.equals(cobrancaId))).getSingle();
        final soma = banco.recebimentos.valor.sum();
        final linha =
            await (banco.selectOnly(banco.recebimentos)
                  ..addColumns([soma])
                  ..where(banco.recebimentos.cobrancaId.equals(cobrancaId)))
                .getSingle();
        final saldo = cobranca.valor - (linha.read(soma) ?? 0);
        if (saldo <= 0) return;
        await banco
            .into(banco.recebimentos)
            .insert(
              RecebimentosCompanion.insert(
                cobrancaId: cobrancaId,
                valor: saldo.toInt(),
                recebidoEm: data,
              ),
            );
      });

  Future<void> desfazerRecebimentos(int cobrancaId) => (banco.delete(
    banco.recebimentos,
  )..where((r) => r.cobrancaId.equals(cobrancaId))).go();

  Future<void> excluirCobranca(CobrancaDetalhada item) => (banco.delete(
    banco.compras,
  )..where((c) => c.id.equals(item.compra.id))).go();
}
