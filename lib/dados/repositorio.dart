import 'package:drift/drift.dart';

import '../core/datas.dart';
import '../core/dinheiro.dart';
import '../dominio/contas.dart';
import '../dominio/estratificacao.dart';
import '../dominio/modelos.dart';
import '../dominio/parcelamento.dart';
import '../dominio/pix.dart';
import '../dominio/recorrencia.dart';
import 'banco.dart';
import 'ids.dart';

class DadosCompra {
  const DadosCompra({
    required this.descricao,
    required this.valorTotal,
    required this.quantidade,
    required this.dataCompra,
    required this.primeiroVencimento,
    required this.partes,
    this.mensal = false,
    this.categoriaId,
    this.grupoId,
    this.cartaoId,
    this.contaId,
    this.estornoDeId,
  });

  final int? grupoId;

  /// Compra de onde vem este estorno, quando é um.
  final int? estornoDeId;

  final int? cartaoId;

  /// Conta de onde o dinheiro saiu, quando não foi no cartão.
  final int? contaId;

  final int? categoriaId;

  final bool mensal;

  final String descricao;
  final int valorTotal;
  final int quantidade;
  final DateTime dataCompra;
  final DateTime primeiroVencimento;
  final List<Parte> partes;
}

class DadosCobranca {
  const DadosCobranca({
    required this.descricao,
    required this.valor,
    required this.pessoaId,
    required this.dataCompra,
    required this.vencimento,
    this.categoriaId,
  });

  final int? categoriaId;
  final String descricao;
  final int valor;
  final int pessoaId;
  final DateTime dataCompra;
  final DateTime vencimento;
}

class AlteracaoNaoPermitida implements Exception {
  const AlteracaoNaoPermitida(this.motivo);

  final String motivo;

  @override
  String toString() => motivo;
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
    String? chavePix,
    String? email,
  }) async {
    final dados = PessoasCompanion(
      nome: Value(nome),
      telefone: Value(telefone),
      chavePix: Value(chavePix),
      email: Value(email),
      ativo: const Value(true),
    );
    if (id == null) {
      await banco
          .into(banco.pessoas)
          .insert(dados.copyWith(id: Value(novoId())));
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
    final pagamento =
        await (banco.select(banco.partesDePagamento)
              ..where((p) => p.pessoaId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final membro =
        await (banco.select(banco.membrosDoGrupo)
              ..where((m) => m.pessoaId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final recorrencia =
        await (banco.select(banco.recorrencias)
              ..where((r) => r.responsavelId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final cartao =
        await (banco.select(banco.cartoesDeCredito)
              ..where((c) => c.pessoaId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final conta =
        await (banco.select(banco.contasBancarias)
              ..where((c) => c.pessoaId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final alvo = banco.pessoas;
    if (cartao == null &&
        conta == null &&
        boleto == null &&
        cobranca == null &&
        recorrencia == null &&
        membro == null &&
        pagamento == null) {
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

  Future<int> salvarBoleto(
    BoletosCompanion dados, {
    int? id,
    bool? repetirTodoMes,
    DateTime? hoje,
    Frequencia frequencia = Frequencia.mensal,
    int? vezes,
  }) => banco.transaction(() async {
    final int boletoId;
    if (id == null) {
      boletoId = await banco
          .into(banco.boletos)
          .insert(dados.copyWith(id: Value(novoId())));
    } else {
      boletoId = id;
      await (banco.update(
        banco.boletos,
      )..where((b) => b.id.equals(id))).write(dados);
    }
    if (repetirTodoMes != null) {
      await _ajustarRepeticao(
        boletoId,
        repetirTodoMes,
        hoje ?? DateTime.now(),
        frequencia,
      );
      if (repetirTodoMes && vezes != null) await _repetirVezes(boletoId, vezes);
    }
    return boletoId;
  });

  /// Repetição com fim: cria de uma vez as [vezes] contas (contando esta) e
  /// encerra a série, para nenhuma outra nascer depois. O que já existia e
  /// ainda não foi pago além desse número sai.
  Future<void> _repetirVezes(int boletoId, int vezes) async {
    final boleto = await (banco.select(
      banco.boletos,
    )..where((b) => b.id.equals(boletoId))).getSingle();
    final serie = await (banco.select(
      banco.recorrencias,
    )..where((r) => r.id.equals(boleto.recorrenciaId!))).getSingle();
    final chaves = proximasOcorrencias(
      serie.frequencia,
      boleto.competencia!,
      vezes - 1,
    );
    final ultima = chaves.lastOrNull ?? boleto.competencia!;
    await banco.customUpdate(
      'DELETE FROM boletos WHERE recorrencia_id = ? AND pago_em IS NULL '
      'AND competencia > ? AND id <> ?',
      variables: [
        Variable.withInt(serie.id),
        Variable.withString(ultima),
        Variable.withInt(boletoId),
      ],
      updates: {banco.boletos},
      updateKind: UpdateKind.delete,
    );
    // Os dados vêm da conta que está sendo salva, e não do modelo da série:
    // editar uma do meio não atualiza o modelo.
    await _criarOcorrencias(
      serie.copyWith(
        nome: boleto.descricao,
        diaVencimento: boleto.vencimento.day,
        valorEstimado: Value(boleto.valorCentavos),
        responsavelId: Value(boleto.responsavelId),
        quemArca: boleto.quemArca,
      ),
      chaves,
      boleto,
    );
    await (banco.update(
      banco.recorrencias,
    )..where((r) => r.id.equals(serie.id))).write(
      RecorrenciasCompanion(
        ativa: const Value(false),
        ultimaCompetencia: Value(ultima),
      ),
    );
  }

  /// Leva nome, valor, responsável, categoria e conta para as próximas contas
  /// da série ainda não pagas. Datas e códigos de cada uma ficam.
  Future<void> atualizarProximosBoletos(int boletoId) =>
      banco.transaction(() async {
        final boleto = await (banco.select(
          banco.boletos,
        )..where((b) => b.id.equals(boletoId))).getSingle();
        final serie = boleto.recorrenciaId;
        if (serie == null) return;
        await (banco.update(banco.boletos)..where(
              (b) =>
                  b.recorrenciaId.equals(serie) &
                  b.pagoEm.isNull() &
                  b.id.equals(boletoId).not() &
                  b.vencimento.isBiggerThanValue(
                    dataParaTexto(boleto.vencimento),
                  ),
            ))
            .write(
              BoletosCompanion(
                descricao: Value(boleto.descricao),
                valorCentavos: Value(boleto.valorCentavos),
                responsavelId: Value(boleto.responsavelId),
                quemArca: Value(boleto.quemArca),
                categoriaId: Value(boleto.categoriaId),
                contaId: Value(boleto.contaId),
              ),
            );
        await (banco.update(
          banco.recorrencias,
        )..where((r) => r.id.equals(serie))).write(
          RecorrenciasCompanion(
            nome: Value(boleto.descricao),
            valorEstimado: Value(boleto.valorCentavos),
            responsavelId: Value(boleto.responsavelId),
            quemArca: Value(boleto.quemArca),
          ),
        );
      });

  Future<void> _ajustarRepeticao(
    int boletoId,
    bool repetir,
    DateTime hoje,
    Frequencia frequencia,
  ) async {
    final boleto = await (banco.select(
      banco.boletos,
    )..where((b) => b.id.equals(boletoId))).getSingle();
    final atualId = boleto.recorrenciaId;
    final atual = atualId == null
        ? null
        : await (banco.select(
            banco.recorrencias,
          )..where((r) => r.id.equals(atualId))).getSingle();
    if (atual == null && !repetir) return;

    final mudouFrequencia = atual != null && atual.frequencia != frequencia;
    final chave = chaveDaOcorrencia(frequencia, boleto.vencimento);
    final competencia = atual == null || mudouFrequencia
        ? chave
        : boleto.competencia ?? chave;
    if (atual == null) {
      final novaId = await banco
          .into(banco.recorrencias)
          .insert(
            RecorrenciasCompanion.insert(
              id: Value(novoId()),
              nome: boleto.descricao,
              diaVencimento: boleto.vencimento.day,
              valorEstimado: Value(boleto.valorCentavos),
              responsavelId: Value(boleto.responsavelId),
              quemArca: boleto.quemArca,
              ultimaCompetencia: competencia,
              frequencia: Value(frequencia),
            ),
          );
      await (banco.update(
        banco.boletos,
      )..where((b) => b.id.equals(boletoId))).write(
        BoletosCompanion(
          recorrenciaId: Value(novaId),
          competencia: Value(competencia),
        ),
      );
      return;
    }

    final alvo = banco.update(banco.recorrencias)
      ..where((r) => r.id.equals(atual.id));
    if (!repetir) {
      await alvo.write(const RecorrenciasCompanion(ativa: Value(false)));
      return;
    }
    if (mudouFrequencia) {
      await banco.customUpdate(
        'DELETE FROM boletos WHERE recorrencia_id = ? AND pago_em IS NULL '
        'AND vencimento > ? AND id <> ?',
        variables: [
          Variable.withInt(atual.id),
          Variable.withString(dataParaTexto(boleto.vencimento)),
          Variable.withInt(boletoId),
        ],
        updates: {banco.boletos},
        updateKind: UpdateKind.delete,
      );
      await alvo.write(
        RecorrenciasCompanion(
          ativa: const Value(true),
          frequencia: Value(frequencia),
          ultimaCompetencia: Value(competencia),
          nome: Value(boleto.descricao),
          diaVencimento: Value(boleto.vencimento.day),
          valorEstimado: Value(boleto.valorCentavos),
          responsavelId: Value(boleto.responsavelId),
          quemArca: Value(boleto.quemArca),
        ),
      );
      await (banco.update(banco.boletos)..where((b) => b.id.equals(boletoId)))
          .write(BoletosCompanion(competencia: Value(competencia)));
      return;
    }
    final ehOMaisNovo = competencia.compareTo(atual.ultimaCompetencia) >= 0;
    await alvo.write(
      RecorrenciasCompanion(
        ativa: const Value(true),
        ultimaCompetencia: Value(
          atual.ativa
              ? atual.ultimaCompetencia
              : maiorCompetencia(atual.ultimaCompetencia, competenciaDe(hoje)),
        ),
        nome: ehOMaisNovo || !atual.ativa
            ? Value(boleto.descricao)
            : const Value.absent(),
        diaVencimento: ehOMaisNovo
            ? Value(boleto.vencimento.day)
            : const Value.absent(),
        valorEstimado: ehOMaisNovo
            ? Value(boleto.valorCentavos)
            : const Value.absent(),
        responsavelId: ehOMaisNovo
            ? Value(boleto.responsavelId)
            : const Value.absent(),
        quemArca: ehOMaisNovo ? Value(boleto.quemArca) : const Value.absent(),
      ),
    );
  }

  Stream<List<Recorrencia>> observarRecorrencias() =>
      banco.select(banco.recorrencias).watch();

  Future<void> excluirSerie(
    int recorrenciaId, {
    DateTime? aPartirDe,
  }) => banco.transaction(() async {
    await banco.customUpdate(
      aPartirDe == null
          ? 'DELETE FROM boletos WHERE recorrencia_id = ?'
          : 'DELETE FROM boletos WHERE recorrencia_id = ? AND vencimento >= ?',
      variables: [
        Variable.withInt(recorrenciaId),
        if (aPartirDe != null) Variable.withString(dataParaTexto(aPartirDe)),
      ],
      updates: {banco.boletos},
      updateKind: UpdateKind.delete,
    );
    if (aPartirDe == null) {
      await (banco.delete(
        banco.recorrencias,
      )..where((r) => r.id.equals(recorrenciaId))).go();
    } else {
      await pararRepeticao(recorrenciaId);
    }
  });

  Future<void> excluirSerieDeEntradas(int serieId) => banco.customUpdate(
    'DELETE FROM entradas WHERE id = ? OR serie_id = ?',
    variables: [Variable.withInt(serieId), Variable.withInt(serieId)],
    updates: {banco.entradas},
    updateKind: UpdateKind.delete,
  );

  Future<void> pararRepeticao(int recorrenciaId) =>
      (banco.update(banco.recorrencias)
            ..where((r) => r.id.equals(recorrenciaId)))
          .write(const RecorrenciasCompanion(ativa: Value(false)));

  Future<void> pararCompraMensal(int compraId) =>
      (banco.update(banco.compras)..where((c) => c.id.equals(compraId))).write(
        const ComprasCompanion(mensal: Value(false)),
      );

  Future<void> gerarRecorrencias(DateTime hoje) => banco.transaction(() async {
    await _gerarBoletos(hoje);
    await _gerarCobrancas(hoje);
    await _gerarEntradas(hoje);
    await _gerarFaturas(hoje);
  });

  Future<void> _gerarFaturas(DateTime hoje) async {
    // Só os meus cartões viram conta a pagar. O cartão de outra pessoa está
    // cadastrado para eu acompanhar, não para eu pagar.
    final cartoes = await (banco.select(
      banco.cartoesDeCredito,
    )..where((c) => c.pessoaId.isNull())).get();
    if (cartoes.isEmpty) return;
    final atual = competenciaDe(hoje);
    final consulta = banco.select(banco.parcelas).join([
      innerJoin(
        banco.compras,
        banco.compras.id.equalsExp(banco.parcelas.compraId),
      ),
    ])..where(banco.compras.cartaoId.isNotNull());
    final somas = <(int, String), int>{};
    for (final linha in await consulta.get()) {
      final parcela = linha.readTable(banco.parcelas);
      final chave = (
        linha.readTable(banco.compras).cartaoId!,
        parcela.competencia,
      );
      somas[chave] = (somas[chave] ?? 0) + parcela.valor;
    }
    for (final cartao in cartoes) {
      final descricao = 'Fatura ${cartao.nome}';
      // Fatura só existe quando há compra nela: cartão parado não enche a
      // lista de contas com fatura vazia todo mês.
      final competencias = {
        for (final chave in somas.keys)
          if (chave.$1 == cartao.id && chave.$2.compareTo(atual) >= 0) chave.$2,
      };
      for (final competencia in competencias) {
        await banco
            .into(banco.boletos)
            .insert(
              BoletosCompanion.insert(
                id: Value(novoId()),
                descricao: descricao,
                vencimento: dataNaCompetencia(competencia, cartao.vencimento),
                quemArca: QuemArca.eu,
                cartaoId: Value(cartao.id),
                competencia: Value(competencia),
                contaId: Value(cartao.contaId),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      final abertas = await (banco.select(
        banco.boletos,
      )..where((b) => b.cartaoId.equals(cartao.id) & b.pagoEm.isNull())).get();
      for (final fatura in abertas) {
        final competencia = fatura.competencia;
        if (competencia == null) continue;
        final soma = somas[(cartao.id, competencia)];
        // Fatura aberta que ficou sem compra nenhuma (a compra foi apagada ou
        // mudou de mês) não tem por que continuar na lista.
        if (soma == null && !fatura.valorDigitado) {
          await (banco.delete(
            banco.boletos,
          )..where((b) => b.id.equals(fatura.id))).go();
          continue;
        }
        // Estorno maior que as compras do mês não deixa a fatura negativa.
        final valor = fatura.valorDigitado
            ? fatura.valorCentavos
            : (soma != null && soma < 0 ? 0 : soma);
        final vencimento = dataNaCompetencia(competencia, cartao.vencimento);
        // Fatura aberta sem conta herda a conta de débito do cartão: quem
        // liga o débito num cartão que já tem fatura espera que a do mês já
        // saia dela. Conta escolhida na própria fatura não é trocada, e
        // fatura paga fica como foi paga.
        final contaId = fatura.contaId ?? cartao.contaId;
        if (valor == fatura.valorCentavos &&
            vencimento == fatura.vencimento &&
            descricao == fatura.descricao &&
            contaId == fatura.contaId) {
          continue;
        }
        await (banco.update(
          banco.boletos,
        )..where((b) => b.id.equals(fatura.id))).write(
          BoletosCompanion(
            valorCentavos: Value(valor),
            vencimento: Value(vencimento),
            descricao: Value(descricao),
            contaId: Value(contaId),
          ),
        );
      }
    }
  }

  /// Lança o total da fatura sem as compras uma a uma. O valor digitado vale
  /// mais que a soma das compras; [valor] nulo volta a usar a soma.
  Future<void> lancarFatura({
    required CartaoDeCredito cartao,
    required String competencia,
    required int? valor,
    DateTime? pagoEm,
    List<({TipoDeAnexo tipo, String nome, Uint8List dados})> anexos = const [],
  }) => banco.transaction(() async {
    if (cartao.pessoaId != null) {
      throw const AlteracaoNaoPermitida(
        'Este cartão é de outra pessoa: a fatura não é conta sua.',
      );
    }
    final existente =
        await (banco.select(banco.boletos)..where(
              (b) =>
                  b.cartaoId.equals(cartao.id) &
                  b.competencia.equals(competencia),
            ))
            .getSingleOrNull();
    if (existente?.pagoEm != null) {
      throw const AlteracaoNaoPermitida(
        'Esta fatura já está paga. Desmarque o pagamento para mudar o valor.',
      );
    }
    if (existente == null && valor == null) return;
    final id = await salvarBoleto(
      existente == null
          ? BoletosCompanion.insert(
              descricao: 'Fatura ${cartao.nome}',
              vencimento: dataNaCompetencia(competencia, cartao.vencimento),
              quemArca: QuemArca.eu,
              cartaoId: Value(cartao.id),
              competencia: Value(competencia),
              contaId: Value(cartao.contaId),
              valorCentavos: Value(valor),
              valorDigitado: const Value(true),
            )
          : BoletosCompanion(
              valorCentavos: Value(valor),
              valorDigitado: Value(valor != null),
            ),
      id: existente?.id,
    );
    for (final anexo in anexos) {
      await anexar(
        boletoId: id,
        tipo: anexo.tipo,
        nome: anexo.nome,
        dados: anexo.dados,
      );
    }
    if (pagoEm != null) await definirPagamento(id, pagoEm);
  });

  /// O total da fatura de vários cartões no mesmo mês, tudo ou nada. Os
  /// [anexos] vêm pelo id do cartão.
  Future<void> lancarFaturas(
    Map<CartaoDeCredito, int> valores,
    String competencia, {
    Map<int, List<({TipoDeAnexo tipo, String nome, Uint8List dados})>> anexos =
        const {},
  }) => banco.transaction(() async {
    for (final MapEntry(key: cartao, value: valor) in valores.entries) {
      await lancarFatura(
        cartao: cartao,
        competencia: competencia,
        valor: valor,
        anexos: anexos[cartao.id] ?? const [],
      );
    }
  });

  Stream<List<CartaoDeCredito>> observarCartoes() => (banco.select(
    banco.cartoesDeCredito,
  )..orderBy([(c) => OrderingTerm.asc(c.nome)])).watch();

  Future<int> salvarCartao(CartoesDeCreditoCompanion dados, {int? id}) async {
    if (id == null) {
      return banco
          .into(banco.cartoesDeCredito)
          .insert(dados.copyWith(id: Value(novoId())));
    }
    await (banco.update(
      banco.cartoesDeCredito,
    )..where((c) => c.id.equals(id))).write(dados);
    return id;
  }

  Stream<List<ContaBancaria>> observarContasBancarias() => (banco.select(
    banco.contasBancarias,
  )..orderBy([(c) => OrderingTerm.asc(c.nome)])).watch();

  Future<int> salvarContaBancaria(ContasBancariasCompanion dados, {int? id}) =>
      banco.transaction(() async {
        final contaId = id ?? novoId();
        if (id == null) {
          await banco
              .into(banco.contasBancarias)
              .insert(dados.copyWith(id: Value(contaId)));
        } else {
          await (banco.update(
            banco.contasBancarias,
          )..where((c) => c.id.equals(id))).write(dados);
        }
        // Só uma conta é a principal: marcar uma desmarca as outras.
        if (dados.principal.present && dados.principal.value) {
          await (banco.update(banco.contasBancarias)
                ..where((c) => c.id.equals(contaId).not()))
              .write(const ContasBancariasCompanion(principal: Value(false)));
        }
        return contaId;
      });

  Future<void> excluirContaBancaria(int id) =>
      (banco.delete(banco.contasBancarias)..where((c) => c.id.equals(id))).go();

  Future<void> excluirCartao(int id) => banco.transaction(() async {
    await (banco.delete(
      banco.boletos,
    )..where((b) => b.cartaoId.equals(id) & b.pagoEm.isNull())).go();
    await (banco.delete(
      banco.cartoesDeCredito,
    )..where((c) => c.id.equals(id))).go();
  });

  Future<void> migrarCartao(int fechamento, int vencimento) =>
      banco.transaction(() async {
        if ((await banco.select(banco.cartoesDeCredito).get()).isNotEmpty) {
          return;
        }
        final id = await banco
            .into(banco.cartoesDeCredito)
            .insert(
              CartoesDeCreditoCompanion.insert(
                id: Value(novoId()),
                nome: 'Cartão',
                fechamento: fechamento,
                vencimento: vencimento,
              ),
            );
        await (banco.update(banco.compras)..where((c) => c.cartaoId.isNull()))
            .write(ComprasCompanion(cartaoId: Value(id)));
      });

  Future<int> salvarCategoria({
    int? id,
    required String nome,
    int? cor,
    int? limite,
  }) async {
    final dados = CategoriasCompanion(
      nome: Value(nome),
      cor: Value(cor),
      limiteMensal: Value(limite),
    );
    if (id == null) {
      return banco
          .into(banco.categorias)
          .insert(dados.copyWith(id: Value(novoId())));
    }
    await (banco.update(
      banco.categorias,
    )..where((c) => c.id.equals(id))).write(dados);
    return id;
  }

  Future<void> _gerarBoletos(DateTime hoje) async {
    final ativas = await (banco.select(
      banco.recorrencias,
    )..where((r) => r.ativa.equals(true))).get();
    for (final modelo in ativas) {
      final pendentes = ocorrenciasPendentes(
        modelo.frequencia,
        modelo.ultimaCompetencia,
        hoje,
      );
      if (pendentes.isEmpty) continue;
      await _criarOcorrencias(
        modelo,
        pendentes,
        await _ultimoDaSerie(modelo.id),
      );
      await (banco.update(
        banco.recorrencias,
      )..where((r) => r.id.equals(modelo.id))).write(
        RecorrenciasCompanion(ultimaCompetencia: Value(pendentes.last)),
      );
    }
  }

  Future<void> _criarOcorrencias(
    Recorrencia modelo,
    List<String> competencias,
    Boleto? anterior,
  ) async {
    final pix = anterior?.chavePix;
    for (final competencia in competencias) {
      await banco
          .into(banco.boletos)
          .insert(
            BoletosCompanion.insert(
              id: Value(novoId()),
              descricao: modelo.nome,
              valorCentavos: Value(modelo.valorEstimado),
              vencimento: dataDaOcorrencia(
                modelo.frequencia,
                competencia,
                modelo.diaVencimento,
              ),
              responsavelId: Value(modelo.responsavelId),
              quemArca: modelo.quemArca,
              recorrenciaId: Value(modelo.id),
              competencia: Value(competencia),
              categoriaId: Value(anterior?.categoriaId),
              // A conta da qual o boleto sai vem do mês anterior, como a
              // categoria: sem isso pagar a luz do mês seguinte não
              // descontaria do saldo da conta.
              contaId: Value(
                modelo.quemArca == QuemArca.eu ? anterior?.contaId : null,
              ),
              chavePix: Value(pix == null || ehPixCopiaECola(pix) ? null : pix),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Future<void> _gerarCobrancas(DateTime hoje) async {
    final mensais = await (banco.select(
      banco.compras,
    )..where((c) => c.mensal.equals(true))).get();
    for (final compra in mensais) {
      final ultima = compra.ultimaCompetencia;
      if (ultima == null) continue;
      final pendentes = competenciasPendentes(ultima, hoje);
      if (pendentes.isEmpty) continue;
      final parcelas =
          await (banco.select(banco.parcelas)
                ..where((p) => p.compraId.equals(compra.id))
                ..orderBy([(p) => OrderingTerm.asc(p.numero)]))
              .get();
      // A repetição é da compra, não das cobranças: assinatura que é só minha
      // (sem ninguém para cobrar) também precisa entrar todo mês.
      if (parcelas.isEmpty) continue;
      final modelo = parcelas.last;
      final partes = await (banco.select(
        banco.cobrancas,
      )..where((c) => c.parcelaId.equals(modelo.id))).get();
      final primeira =
          await (banco.select(banco.cobrancas)
                ..where((c) => c.parcelaId.equals(parcelas.first.id))
                ..limit(1))
              .getSingleOrNull();
      final diaDoVencimento = primeira?.vencimento.day ?? 1;
      var numero = modelo.numero;
      for (final competencia in pendentes) {
        numero++;
        final parcelaId = await banco
            .into(banco.parcelas)
            .insert(
              ParcelasCompanion.insert(
                id: Value(novoId()),
                compraId: compra.id,
                numero: numero,
                competencia: competencia,
                valor: modelo.valor,
              ),
            );
        for (final parte in partes) {
          await banco
              .into(banco.cobrancas)
              .insert(
                CobrancasCompanion.insert(
                  id: Value(novoId()),
                  parcelaId: parcelaId,
                  pessoaId: parte.pessoaId,
                  valor: parte.valor,
                  vencimento: dataNaCompetencia(competencia, diaDoVencimento),
                ),
              );
        }
      }
      await (banco.update(banco.compras)..where((c) => c.id.equals(compra.id)))
          .write(ComprasCompanion(ultimaCompetencia: Value(pendentes.last)));
    }
  }

  /// A conta de onde um lançamento sem conta deve sair: a principal ou a
  /// única que eu tenho. Sem isso o saldo da conta ignoraria o pagamento sem
  /// avisar ninguém.
  Future<int?> _contaPadrao() async => contaPadrao(
    await (banco.select(
      banco.contasBancarias,
    )..where((c) => c.pessoaId.isNull())).get(),
  );

  /// Marca (ou desmarca) o pagamento. [valorPago] só é gravado quando saiu
  /// um valor diferente do boleto; desmarcar limpa os dois. [mesDoOrcamento]
  /// só vai quando a conta pesa num mês que não é o do vencimento. Conta minha sem
  /// conta ganha a padrão ao ser paga; a conta da família não, porque o
  /// dinheiro não sai de mim.
  Future<void> definirPagamento(
    int boletoId,
    DateTime? pagoEm, {
    Value<int?> valorPago = const Value.absent(),
    String? mesDoOrcamento,
  }) => banco.transaction(() async {
    var conta = const Value<int?>.absent();
    if (pagoEm != null) {
      final boleto = await (banco.select(
        banco.boletos,
      )..where((b) => b.id.equals(boletoId))).getSingleOrNull();
      if (boleto != null &&
          boleto.contaId == null &&
          boleto.quemArca == QuemArca.eu) {
        final padrao = await _contaPadrao();
        if (padrao != null) conta = Value(padrao);
      }
    }
    await (banco.update(
      banco.boletos,
    )..where((b) => b.id.equals(boletoId))).write(
      BoletosCompanion(
        pagoEm: Value(pagoEm),
        valorPago: pagoEm == null ? const Value(null) : valorPago,
        mesDoOrcamento: Value(pagoEm == null ? null : mesDoOrcamento),
        contaId: conta,
      ),
    );
  });

  /// Volta o pagamento ao que era antes, a partir de uma cópia do boleto
  /// tirada antes da mudança. Serve ao "Desfazer": desmarcar o pagamento limpa
  /// o valor pago, e restaurar só a data deixaria a multa para trás.
  Future<void> restaurarPagamento(Boleto antes) =>
      (banco.update(banco.boletos)..where((b) => b.id.equals(antes.id))).write(
        BoletosCompanion(
          pagoEm: Value(antes.pagoEm),
          valorPago: Value(antes.valorPago),
          mesDoOrcamento: Value(antes.mesDoOrcamento),
        ),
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
            parcela: linha.readTable(banco.parcelas),
            compra: linha.readTable(banco.compras),
            pessoa: linha.readTable(banco.pessoas),
            recebido: linha.read(recebido) ?? 0,
          ),
      ],
    );
  }

  Stream<List<ParcelaDoCartao>> observarParcelasDoCartao(int cartaoId) {
    final consulta = banco.select(banco.parcelas).join([
      innerJoin(
        banco.compras,
        banco.compras.id.equalsExp(banco.parcelas.compraId),
      ),
    ])..where(banco.compras.cartaoId.equals(cartaoId));
    return consulta.watch().map(
      (linhas) => [
        for (final linha in linhas)
          ParcelaDoCartao(
            compra: linha.readTable(banco.compras),
            parcela: linha.readTable(banco.parcelas),
          ),
      ],
    );
  }

  /// Lança um crédito na fatura do cartão: compra devolvida ou cobrança
  /// indevida. É uma compra de valor negativo na mesma categoria, para que a
  /// fatura e a categoria abatam sem apagar o histórico da compra original.
  /// Quanto desta compra já voltou como estorno.
  Future<int> valorJaEstornado(int compraId) async {
    final soma = banco.compras.valorTotal.sum();
    final linha =
        await (banco.selectOnly(banco.compras)
              ..addColumns([soma])
              ..where(banco.compras.estornoDeId.equals(compraId)))
            .getSingle();
    return -(linha.read(soma) ?? 0);
  }

  Future<void> estornarCompra(
    Compra compra, {
    required int valor,
    required DateTime data,
  }) async {
    if (compra.cartaoId == null) {
      throw const AlteracaoNaoPermitida('Só compra no cartão tem estorno.');
    }
    if (compra.valorTotal <= 0) {
      throw const AlteracaoNaoPermitida('Esta já é um estorno.');
    }
    if (valor <= 0 || valor > compra.valorTotal) {
      throw const AlteracaoNaoPermitida(
        'O estorno precisa ser maior que zero e até o valor da compra.',
      );
    }
    final jaEstornado = await valorJaEstornado(compra.id);
    if (jaEstornado + valor > compra.valorTotal) {
      final resta = compra.valorTotal - jaEstornado;
      throw AlteracaoNaoPermitida(
        resta <= 0
            ? 'Esta compra já foi estornada por inteiro.'
            : 'Já foram estornados ${formatarCentavos(jaEstornado)} desta '
                  'compra. Só dá para estornar mais ${formatarCentavos(resta)}.',
      );
    }
    final dividida =
        await (banco.select(banco.cobrancas).join([
                innerJoin(
                  banco.parcelas,
                  banco.parcelas.id.equalsExp(banco.cobrancas.parcelaId),
                ),
              ])
              ..where(banco.parcelas.compraId.equals(compra.id))
              ..limit(1))
            .get();
    if (dividida.isNotEmpty) {
      throw const AlteracaoNaoPermitida(
        'Esta compra foi dividida com outras pessoas. Ajuste o valor pela '
        'cobrança para elas pagarem só o que ficou.',
      );
    }
    await criarCompra(
      DadosCompra(
        descricao: 'Estorno: ${compra.descricao}',
        valorTotal: -valor,
        quantidade: 1,
        dataCompra: data,
        primeiroVencimento: data,
        partes: const [],
        categoriaId: compra.categoriaId,
        cartaoId: compra.cartaoId,
        estornoDeId: compra.id,
      ),
    );
  }

  Future<void> criarCompra(DadosCompra dados) {
    final plano = planejarParcelas(
      total: dados.valorTotal,
      quantidade: dados.mensal ? 1 : dados.quantidade,
      primeiroVencimento: dados.primeiroVencimento,
      partes: dados.partes,
    );
    return banco.transaction(() async {
      final compraId = await banco
          .into(banco.compras)
          .insert(
            ComprasCompanion.insert(
              id: Value(novoId()),
              descricao: dados.descricao,
              dataCompra: dados.dataCompra,
              valorTotal: dados.valorTotal,
              qtdParcelas: Value(plano.length),
              mensal: Value(dados.mensal),
              categoriaId: Value(dados.categoriaId),
              grupoId: Value(dados.grupoId),
              cartaoId: Value(dados.cartaoId),
              contaId: Value(dados.cartaoId == null ? dados.contaId : null),
              estornoDeId: Value(dados.estornoDeId),
              ultimaCompetencia: Value(
                dados.mensal ? competenciaDe(dados.primeiroVencimento) : null,
              ),
            ),
          );
      for (final parcela in plano) {
        final parcelaId = await banco
            .into(banco.parcelas)
            .insert(
              ParcelasCompanion.insert(
                id: Value(novoId()),
                compraId: compraId,
                numero: parcela.numero,
                competencia: competenciaDe(parcela.vencimento),
                valor: parcela.valor,
              ),
            );
        for (final parte in parcela.partes) {
          await banco
              .into(banco.cobrancas)
              .insert(
                CobrancasCompanion.insert(
                  id: Value(novoId()),
                  parcelaId: parcelaId,
                  pessoaId: parte.pessoaId,
                  valor: parte.valor,
                  vencimento: parcela.vencimento,
                ),
              );
        }
      }
    });
  }

  Future<void> atualizarCobranca(
    CobrancaDetalhada atual,
    DadosCobranca dados,
  ) => banco.transaction(() async {
    final compra = await (banco.select(
      banco.compras,
    )..where((c) => c.id.equals(atual.compra.id))).getSingle();
    final parcela = await (banco.select(
      banco.parcelas,
    )..where((p) => p.id.equals(atual.parcela.id))).getSingle();
    final cobranca = await (banco.select(
      banco.cobrancas,
    )..where((c) => c.id.equals(atual.cobranca.id))).getSingle();
    final soma = banco.recebimentos.valor.sum();
    final linha =
        await (banco.selectOnly(banco.recebimentos)
              ..addColumns([soma])
              ..where(banco.recebimentos.cobrancaId.equals(cobranca.id)))
            .getSingle();
    final recebido = (linha.read(soma) ?? 0).toInt();
    if (recebido > 0 && dados.pessoaId != cobranca.pessoaId) {
      throw const AlteracaoNaoPermitida(
        'Desfaça o recebimento antes de trocar a pessoa.',
      );
    }
    if (dados.valor < recebido) {
      throw const AlteracaoNaoPermitida(
        'O valor não pode ficar abaixo do que já foi recebido.',
      );
    }
    final diferenca = dados.valor - cobranca.valor;

    await (banco.update(
      banco.compras,
    )..where((c) => c.id.equals(compra.id))).write(
      ComprasCompanion(
        descricao: Value(dados.descricao),
        dataCompra: Value(dados.dataCompra),
        valorTotal: Value(compra.valorTotal + diferenca),
        categoriaId: Value(dados.categoriaId),
      ),
    );
    await (banco.update(
      banco.parcelas,
    )..where((p) => p.id.equals(parcela.id))).write(
      ParcelasCompanion(
        valor: Value(parcela.valor + diferenca),
        competencia: Value(competenciaDe(dados.vencimento)),
      ),
    );
    final mudouConteudo = diferenca != 0 || dados.pessoaId != cobranca.pessoaId;
    await (banco.update(
      banco.cobrancas,
    )..where((c) => c.id.equals(cobranca.id))).write(
      CobrancasCompanion(
        pessoaId: Value(dados.pessoaId),
        valor: Value(dados.valor),
        vencimento: Value(dados.vencimento),
        enviadaEm: mudouConteudo ? const Value(null) : const Value.absent(),
      ),
    );
  });

  /// Traz para a fatura de agora as parcelas que ainda iam vir: quitar uma
  /// compra parcelada antes do fim. Se a fatura de agora já foi paga, vai para
  /// a primeira aberta, porque uma fatura paga não é recalculada e o valor
  /// ficaria sem lugar. Quem me deve parte também passa a dever agora.
  Future<void> anteciparParcelas(Compra compra, DateTime hoje) =>
      banco.transaction(() async {
        if (compra.mensal) {
          throw const AlteracaoNaoPermitida(
            'Compra mensal não tem parcelas para antecipar.',
          );
        }
        final pagas = compra.cartaoId == null
            ? <String>{}
            : {
                for (final fatura
                    in await (banco.select(banco.boletos)..where(
                          (b) =>
                              b.cartaoId.equals(compra.cartaoId!) &
                              b.pagoEm.isNotNull(),
                        ))
                        .get())
                  ?fatura.competencia,
              };
        var destino = competenciaDe(hoje);
        while (pagas.contains(destino)) {
          final partes = destino.split('-');
          final proximo = DateTime(
            int.parse(partes[0]),
            int.parse(partes[1]) + 1,
          );
          destino = competenciaDe(proximo);
        }
        final futuras =
            await (banco.select(banco.parcelas)..where(
                  (p) =>
                      p.compraId.equals(compra.id) &
                      p.competencia.isBiggerThanValue(destino),
                ))
                .get();
        if (futuras.isEmpty) {
          throw const AlteracaoNaoPermitida(
            'Não há parcelas futuras para antecipar.',
          );
        }
        final ids = [for (final p in futuras) p.id];
        await (banco.update(banco.parcelas)..where((p) => p.id.isIn(ids)))
            .write(ParcelasCompanion(competencia: Value(destino)));
        // Só cobrança que ainda tem saldo muda de data: o que já foi pago
        // fica com o vencimento que tinha.
        await banco.customUpdate(
          'UPDATE cobrancas SET vencimento = ? '
          'WHERE parcela_id IN (${ids.map((_) => '?').join(', ')}) '
          'AND valor > COALESCE((SELECT SUM(valor) FROM recebimentos '
          'WHERE recebimentos.cobranca_id = cobrancas.id), 0)',
          variables: [
            Variable.withString(dataParaTexto(hoje)),
            for (final id in ids) Variable.withInt(id),
          ],
          updates: {banco.cobrancas},
          updateKind: UpdateKind.update,
        );
      });

  Future<void> alterarParcelamento(
    CobrancaDetalhada base, {
    required int quantidade,
    required bool igualarValor,
  }) => banco.transaction(() async {
    if (quantidade < 1 || quantidade > maximoDeParcelas) {
      throw const AlteracaoNaoPermitida(
        'O número de parcelas vai de 1 a $maximoDeParcelas.',
      );
    }
    final compra = await (banco.select(
      banco.compras,
    )..where((c) => c.id.equals(base.compra.id))).getSingle();
    if (compra.mensal) {
      throw const AlteracaoNaoPermitida(
        'Compra mensal não tem número de parcelas.',
      );
    }
    final parcelas =
        await (banco.select(banco.parcelas)
              ..where((p) => p.compraId.equals(compra.id))
              ..orderBy([(p) => OrderingTerm.asc(p.numero)]))
            .get();
    final modelo = parcelas.firstWhere((p) => p.id == base.parcela.id);
    final partesDoModelo = await (banco.select(
      banco.cobrancas,
    )..where((c) => c.parcelaId.equals(modelo.id))).get();

    Future<List<Cobranca>> cobrancasDe(int parcelaId) => (banco.select(
      banco.cobrancas,
    )..where((c) => c.parcelaId.equals(parcelaId))).get();

    Future<bool> temRecebimento(int parcelaId) async {
      final recebido =
          await (banco.select(banco.recebimentos).join([
                  innerJoin(
                    banco.cobrancas,
                    banco.cobrancas.id.equalsExp(banco.recebimentos.cobrancaId),
                  ),
                ])
                ..where(banco.cobrancas.parcelaId.equals(parcelaId))
                ..limit(1))
              .get();
      return recebido.isNotEmpty;
    }

    Future<void> copiarPartes(int parcelaId, DateTime vencimento) async {
      for (final parte in partesDoModelo) {
        await banco
            .into(banco.cobrancas)
            .insert(
              CobrancasCompanion.insert(
                id: Value(novoId()),
                parcelaId: parcelaId,
                pessoaId: parte.pessoaId,
                valor: parte.valor,
                vencimento: vencimento,
              ),
            );
      }
    }

    if (igualarValor) {
      for (final parcela in parcelas) {
        if (parcela.id == modelo.id || await temRecebimento(parcela.id)) {
          continue;
        }
        final antigas = await cobrancasDe(parcela.id);
        final vencimento = antigas.isEmpty
            ? dataNaCompetencia(parcela.competencia, 1)
            : antigas.first.vencimento;
        await (banco.delete(
          banco.cobrancas,
        )..where((c) => c.parcelaId.equals(parcela.id))).go();
        await (banco.update(banco.parcelas)
              ..where((p) => p.id.equals(parcela.id)))
            .write(ParcelasCompanion(valor: Value(modelo.valor)));
        await copiarPartes(parcela.id, vencimento);
      }
    }

    if (quantidade < parcelas.length) {
      final saem = parcelas.where((p) => p.numero > quantidade).toList();
      for (final parcela in saem) {
        if (await temRecebimento(parcela.id)) {
          throw const AlteracaoNaoPermitida(
            'Há parcelas já recebidas depois da nova última. Desfaça o '
            'recebimento antes de diminuir.',
          );
        }
      }
      await (banco.delete(
        banco.parcelas,
      )..where((p) => p.id.isIn([for (final p in saem) p.id]))).go();
    } else if (quantidade > parcelas.length) {
      final ultima = parcelas.last;
      final dia = (await cobrancasDe(ultima.id)).firstOrNull?.vencimento.day;
      var competencia = ultima.competencia;
      for (var numero = parcelas.length + 1; numero <= quantidade; numero++) {
        final partida = DateTime.parse('$competencia-01');
        competencia = competenciaDe(DateTime(partida.year, partida.month + 1));
        final parcelaId = await banco
            .into(banco.parcelas)
            .insert(
              ParcelasCompanion.insert(
                id: Value(novoId()),
                compraId: compra.id,
                numero: numero,
                competencia: competencia,
                valor: modelo.valor,
              ),
            );
        await copiarPartes(parcelaId, dataNaCompetencia(competencia, dia ?? 1));
      }
    }

    final soma = banco.parcelas.valor.sum();
    final total =
        await (banco.selectOnly(banco.parcelas)
              ..addColumns([soma])
              ..where(banco.parcelas.compraId.equals(compra.id)))
            .getSingle();
    await (banco.update(
      banco.compras,
    )..where((c) => c.id.equals(compra.id))).write(
      ComprasCompanion(
        qtdParcelas: Value(quantidade),
        valorTotal: Value((total.read(soma) ?? 0).toInt()),
      ),
    );
  });

  Future<void> marcarCobrancasEnviadas(List<int> ids, DateTime quando) =>
      (banco.update(banco.cobrancas)..where((c) => c.id.isIn(ids))).write(
        CobrancasCompanion(enviadaEm: Value(quando)),
      );

  Future<void> marcarBoletoEnviado(int id, DateTime quando) =>
      (banco.update(banco.boletos)..where((b) => b.id.equals(id))).write(
        BoletosCompanion(enviadoEm: Value(quando)),
      );

  Stream<List<ChavePix>> observarChaves() =>
      (banco.select(banco.chavesPix)..orderBy([
            (c) => OrderingTerm.desc(c.padrao),
            (c) => OrderingTerm.asc(c.apelido.lower()),
          ]))
          .watch();

  Future<void> salvarChave({
    int? id,
    required String apelido,
    required String tipo,
    required String chave,
    required bool padrao,
    String? titular,
    String? cidade,
  }) => banco.transaction(() async {
    if (padrao) {
      await banco
          .update(banco.chavesPix)
          .write(const ChavesPixCompanion(padrao: Value(false)));
    }
    final dados = ChavesPixCompanion(
      apelido: Value(apelido),
      tipo: Value(tipo),
      chave: Value(chave),
      padrao: Value(padrao),
      titular: Value(titular),
      cidade: Value(cidade),
    );
    if (id == null) {
      await banco
          .into(banco.chavesPix)
          .insert(dados.copyWith(id: Value(novoId())));
    } else {
      await (banco.update(
        banco.chavesPix,
      )..where((c) => c.id.equals(id))).write(dados);
    }
  });

  Future<void> excluirChave(int id) =>
      (banco.delete(banco.chavesPix)..where((c) => c.id.equals(id))).go();

  Future<void> receberSaldo(int cobrancaId, DateTime data, {int? contaId}) =>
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
                id: Value(novoId()),
                cobrancaId: cobrancaId,
                valor: saldo.toInt(),
                recebidoEm: data,
                contaId: Value(contaId),
              ),
            );
      });

  Future<void> desfazerRecebimentos(int cobrancaId) => (banco.delete(
    banco.recebimentos,
  )..where((r) => r.cobrancaId.equals(cobrancaId))).go();

  Future<void> excluirCobranca(CobrancaDetalhada item) =>
      banco.transaction(() async {
        await (banco.delete(
          banco.cobrancas,
        )..where((c) => c.id.equals(item.cobranca.id))).go();
        final restantes =
            await (banco.select(banco.cobrancas).join([
                    innerJoin(
                      banco.parcelas,
                      banco.parcelas.id.equalsExp(banco.cobrancas.parcelaId),
                    ),
                  ])
                  ..where(banco.parcelas.compraId.equals(item.compra.id))
                  ..limit(1))
                .get();
        if (restantes.isEmpty) await excluirCompra(item.compra.id);
      });

  /// Apagar a compra leva junto os estornos dela: um crédito sem a compra de
  /// origem abateria a fatura à toa.
  Future<void> excluirCompra(int id) => banco.transaction(() async {
    await (banco.delete(
      banco.compras,
    )..where((c) => c.estornoDeId.equals(id))).go();
    await (banco.delete(banco.compras)..where((c) => c.id.equals(id))).go();
  });

  Future<Boleto?> _ultimoDaSerie(int recorrenciaId) =>
      (banco.select(banco.boletos)
            ..where((b) => b.recorrenciaId.equals(recorrenciaId))
            ..orderBy([(b) => OrderingTerm.desc(b.competencia)])
            ..limit(1))
          .getSingleOrNull();

  Stream<List<GrupoComMembros>> observarGrupos() {
    final consulta =
        banco.select(banco.grupos).join([
          leftOuterJoin(
            banco.membrosDoGrupo,
            banco.membrosDoGrupo.grupoId.equalsExp(banco.grupos.id),
          ),
          leftOuterJoin(
            banco.pessoas,
            banco.pessoas.id.equalsExp(banco.membrosDoGrupo.pessoaId),
          ),
        ])..orderBy([
          OrderingTerm.desc(banco.grupos.id),
          OrderingTerm.desc(banco.pessoas.ehEu),
          OrderingTerm.asc(banco.pessoas.nome.lower()),
        ]);
    return consulta.watch().map((linhas) {
      final grupos = <int, GrupoComMembros>{};
      for (final linha in linhas) {
        final grupo = linha.readTable(banco.grupos);
        final atual = grupos.putIfAbsent(
          grupo.id,
          () => GrupoComMembros(grupo: grupo, membros: []),
        );
        final membro = linha.readTableOrNull(banco.membrosDoGrupo);
        final pessoa = linha.readTableOrNull(banco.pessoas);
        if (membro != null && pessoa != null) {
          atual.membros.add(Membro(pessoa: pessoa, cotas: membro.cotas));
        }
      }
      return grupos.values.toList();
    });
  }

  Future<int> salvarGrupo({
    int? id,
    required String nome,
    required Map<int, int> cotasPorPessoa,
  }) => banco.transaction(() async {
    final int grupoId;
    if (id == null) {
      grupoId = await banco
          .into(banco.grupos)
          .insert(GruposCompanion.insert(id: Value(novoId()), nome: nome));
    } else {
      grupoId = id;
      await (banco.update(banco.grupos)..where((g) => g.id.equals(id))).write(
        GruposCompanion(nome: Value(nome)),
      );
      await (banco.delete(
        banco.membrosDoGrupo,
      )..where((m) => m.grupoId.equals(id))).go();
    }
    for (final membro in cotasPorPessoa.entries) {
      await banco
          .into(banco.membrosDoGrupo)
          .insert(
            MembrosDoGrupoCompanion.insert(
              id: Value(novoId()),
              grupoId: grupoId,
              pessoaId: membro.key,
              cotas: Value(membro.value),
            ),
          );
    }
    return grupoId;
  });

  Future<void> definirEncerramento(int grupoId, DateTime? quando) =>
      (banco.update(banco.grupos)..where((g) => g.id.equals(grupoId))).write(
        GruposCompanion(encerradoEm: Value(quando)),
      );

  Stream<int> observarTamanhoDosAnexos() => banco
      .customSelect(
        'SELECT COALESCE(SUM(LENGTH(dados)), 0) AS total FROM anexos',
        readsFrom: {banco.anexos},
      )
      .map((linha) => linha.read<int>('total'))
      .watchSingle();

  Future<int> limparAnexosAntigos(DateTime hoje) async {
    final limite = dataParaTexto(somarDias(hoje, -diasParaGuardarAnexos));
    final apagados = await banco.customUpdate(
      'DELETE FROM anexos WHERE '
      'boleto_id IN (SELECT id FROM boletos '
      'WHERE pago_em IS NOT NULL AND pago_em < ?1) '
      'OR cobranca_id IN (SELECT c.id FROM cobrancas c '
      'WHERE c.valor <= (SELECT COALESCE(SUM(r.valor), 0) '
      'FROM recebimentos r WHERE r.cobranca_id = c.id) '
      'AND (SELECT MAX(r.recebido_em) FROM recebimentos r '
      'WHERE r.cobranca_id = c.id) < ?1) '
      'OR cobranca_id IN (SELECT c.id FROM cobrancas c '
      'JOIN parcelas p ON p.id = c.parcela_id '
      'JOIN compras co ON co.id = p.compra_id '
      'JOIN grupos g ON g.id = co.grupo_id '
      'WHERE g.encerrado_em IS NOT NULL AND g.encerrado_em < ?1)',
      variables: [Variable.withString(limite)],
      updates: {banco.anexos},
      updateKind: UpdateKind.delete,
    );
    if (apagados > 0) await banco.customStatement('VACUUM');
    return apagados;
  }

  Future<void> excluirGrupo(int id) =>
      (banco.delete(banco.grupos)..where((g) => g.id.equals(id))).go();

  Stream<List<Compra>> observarGastosDeGrupo() =>
      (banco.select(banco.compras)
            ..where((c) => c.grupoId.isNotNull())
            ..orderBy([
              (c) => OrderingTerm.desc(c.dataCompra),
              (c) => OrderingTerm.desc(c.id),
            ]))
          .watch();

  Stream<List<Categoria>> observarCategorias() => (banco.select(
    banco.categorias,
  )..orderBy([(c) => OrderingTerm.asc(c.nome.lower())])).watch();

  Future<int> criarCategoria(String nome) => banco.transaction(() async {
    final existente = await (banco.select(
      banco.categorias,
    )..where((c) => c.nome.lower().equals(nome.toLowerCase()))).get();
    if (existente.isNotEmpty) return existente.first.id;
    return banco
        .into(banco.categorias)
        .insert(CategoriasCompanion.insert(id: Value(novoId()), nome: nome));
  });

  Future<void> excluirCategoria(int id) =>
      (banco.delete(banco.categorias)..where((c) => c.id.equals(id))).go();

  Stream<List<Entrada>> observarEntradas() => (banco.select(
    banco.entradas,
  )..orderBy([(e) => OrderingTerm.desc(e.data)])).watch();

  Future<void> salvarEntrada({
    int? id,
    required String descricao,
    required int valor,
    required DateTime data,
    TipoDeEntrada tipo = TipoDeEntrada.outro,
    bool? repetir,
    Frequencia? frequencia,
    Value<DateTime?> recebidoEm = const Value.absent(),
    Value<int?> contaId = const Value.absent(),
  }) async {
    final dados = EntradasCompanion(
      descricao: Value(descricao),
      valor: Value(valor),
      data: Value(data),
      tipo: Value(tipo),
      recebidoEm: recebidoEm,
      contaId: contaId,
      repetir: repetir == null ? const Value.absent() : Value(repetir),
      frequencia: frequencia == null ? const Value.absent() : Value(frequencia),
      ultimaCompetencia: id == null || repetir == true || frequencia != null
          ? Value(chaveDaOcorrencia(frequencia ?? Frequencia.mensal, data))
          : const Value.absent(),
    );
    if (id == null) {
      await banco
          .into(banco.entradas)
          .insert(dados.copyWith(id: Value(novoId())));
    } else {
      await (banco.update(
        banco.entradas,
      )..where((e) => e.id.equals(id))).write(dados);
    }
  }

  /// Marca (ou desmarca) a entrada como recebida. Entrada sem conta cai na
  /// conta padrão: sem isso o salário recebido não entraria no saldo de conta
  /// nenhuma.
  Future<void> marcarEntradaRecebida(int id, DateTime? quando) =>
      banco.transaction(() async {
        var conta = const Value<int?>.absent();
        if (quando != null) {
          final entrada = await (banco.select(
            banco.entradas,
          )..where((e) => e.id.equals(id))).getSingleOrNull();
          if (entrada != null && entrada.contaId == null) {
            final padrao = await _contaPadrao();
            if (padrao != null) conta = Value(padrao);
          }
        }
        await (banco.update(
          banco.entradas,
        )..where((e) => e.id.equals(id))).write(
          EntradasCompanion(recebidoEm: Value(quando), contaId: conta),
        );
      });

  Future<void> atualizarProximasEntradas({
    required int serieId,
    required DateTime aPartirDe,
    required String descricao,
    required int valor,
    required TipoDeEntrada tipo,
  }) async {
    final dados = EntradasCompanion(
      descricao: Value(descricao),
      valor: Value(valor),
      tipo: Value(tipo),
    );
    await (banco.update(
      banco.entradas,
    )..where((e) => e.id.equals(serieId))).write(dados);
    await (banco.update(banco.entradas)..where(
          (e) =>
              e.serieId.equals(serieId) &
              e.data.isBiggerOrEqualValue(dataParaTexto(aPartirDe)),
        ))
        .write(dados);
  }

  Future<void> _gerarEntradas(DateTime hoje) async {
    final series = await (banco.select(
      banco.entradas,
    )..where((e) => e.repetir.equals(true))).get();
    for (final modelo in series) {
      final pendentes = ocorrenciasPendentes(
        modelo.frequencia,
        modelo.ultimaCompetencia ??
            chaveDaOcorrencia(modelo.frequencia, modelo.data),
        hoje,
        meses: mesesDeEntradasAFrente,
      );
      if (pendentes.isEmpty) continue;
      for (final competencia in pendentes) {
        await banco
            .into(banco.entradas)
            .insert(
              EntradasCompanion.insert(
                id: Value(novoId()),
                descricao: modelo.descricao,
                valor: modelo.valor,
                data: dataDaOcorrencia(
                  modelo.frequencia,
                  competencia,
                  modelo.data.day,
                ),
                tipo: Value(modelo.tipo),
                serieId: Value(modelo.id),
                // O salário de cada mês cai na mesma conta do primeiro: sem
                // isso marcar como recebido não creditaria conta nenhuma.
                contaId: Value(modelo.contaId),
              ),
            );
      }
      await (banco.update(banco.entradas)..where((e) => e.id.equals(modelo.id)))
          .write(EntradasCompanion(ultimaCompetencia: Value(pendentes.last)));
    }
  }

  Stream<List<ReservaComSaldo>> observarReservas() {
    final soma = banco.movimentosDeReserva.valor.sum();
    final consulta =
        banco.select(banco.reservas).join([
            leftOuterJoin(
              banco.movimentosDeReserva,
              banco.movimentosDeReserva.reservaId.equalsExp(banco.reservas.id),
              useColumns: false,
            ),
          ])
          ..addColumns([soma])
          ..groupBy([banco.reservas.id])
          ..orderBy([OrderingTerm.asc(banco.reservas.nome.lower())]);
    return consulta.watch().map(
      (linhas) => [
        for (final linha in linhas)
          ReservaComSaldo(
            reserva: linha.readTable(banco.reservas),
            saldo: linha.read(soma) ?? 0,
          ),
      ],
    );
  }

  Stream<List<MovimentoDeReserva>> observarMovimentos(int reservaId) =>
      (banco.select(banco.movimentosDeReserva)
            ..where((m) => m.reservaId.equals(reservaId))
            ..orderBy([
              (m) => OrderingTerm.desc(m.data),
              (m) => OrderingTerm.desc(m.id),
            ]))
          .watch();

  /// Todos os movimentos de todas as reservas: a tela de Finanças usa para
  /// saber quanto do mês foi guardado, e o saldo da conta para saber o que
  /// saiu dela.
  Stream<List<MovimentoDeReserva>> observarMovimentosDeReserva() =>
      banco.select(banco.movimentosDeReserva).watch();

  Future<int> salvarReserva({int? id, required String nome, int? meta}) async {
    final dados = ReservasCompanion(nome: Value(nome), meta: Value(meta));
    if (id == null) {
      return banco
          .into(banco.reservas)
          .insert(dados.copyWith(id: Value(novoId())));
    }
    await (banco.update(
      banco.reservas,
    )..where((r) => r.id.equals(id))).write(dados);
    return id;
  }

  /// Reserva com dinheiro não sai: os movimentos dela iriam junto, e a conta
  /// de onde o dinheiro saiu voltaria a subir como se ele tivesse voltado.
  /// Primeiro se retira, depois se exclui.
  Future<void> excluirReserva(int id) => banco.transaction(() async {
    final soma = banco.movimentosDeReserva.valor.sum();
    final linha =
        await (banco.selectOnly(banco.movimentosDeReserva)
              ..addColumns([soma])
              ..where(banco.movimentosDeReserva.reservaId.equals(id)))
            .getSingle();
    if ((linha.read(soma) ?? 0) != 0) {
      throw const AlteracaoNaoPermitida(
        'Ainda tem dinheiro nesta reserva. Retire primeiro, dizendo para '
        'qual conta ele volta, e depois exclua.',
      );
    }
    await (banco.delete(banco.reservas)..where((r) => r.id.equals(id))).go();
  });

  Future<void> movimentarReserva(
    int reservaId,
    int valor,
    DateTime data, {
    int? contaId,
  }) => banco.transaction(() async {
    if (valor == 0) {
      throw const AlteracaoNaoPermitida('Informe um valor.');
    }
    if (valor < 0) {
      final soma = banco.movimentosDeReserva.valor.sum();
      final linha =
          await (banco.selectOnly(banco.movimentosDeReserva)
                ..addColumns([soma])
                ..where(banco.movimentosDeReserva.reservaId.equals(reservaId)))
              .getSingle();
      if ((linha.read(soma) ?? 0) + valor < 0) {
        throw const AlteracaoNaoPermitida(
          'Não dá para retirar mais do que está guardado.',
        );
      }
    }
    await banco
        .into(banco.movimentosDeReserva)
        .insert(
          MovimentosDeReservaCompanion.insert(
            id: Value(novoId()),
            reservaId: reservaId,
            valor: valor,
            data: data,
            contaId: Value(contaId),
          ),
        );
  });

  Future<void> definirLimite(int categoriaId, int? limite) =>
      (banco.update(banco.categorias)..where((c) => c.id.equals(categoriaId)))
          .write(CategoriasCompanion(limiteMensal: Value(limite)));

  Stream<List<PagamentoComPartes>> observarPagamentosDeGrupo() {
    final consulta = banco.select(banco.pagamentosDeGrupo).join([
      leftOuterJoin(
        banco.partesDePagamento,
        banco.partesDePagamento.pagamentoId.equalsExp(
          banco.pagamentosDeGrupo.id,
        ),
      ),
    ])..orderBy([OrderingTerm.desc(banco.pagamentosDeGrupo.data)]);
    return consulta.watch().map((linhas) {
      final mapa = <int, PagamentoComPartes>{};
      for (final linha in linhas) {
        final pagamento = linha.readTable(banco.pagamentosDeGrupo);
        final atual = mapa.putIfAbsent(
          pagamento.id,
          () => PagamentoComPartes(pagamento: pagamento, partes: {}),
        );
        final parte = linha.readTableOrNull(banco.partesDePagamento);
        if (parte != null) atual.partes[parte.pessoaId] = parte.valor;
      }
      return mapa.values.toList();
    });
  }

  Future<void> registrarPagamentoDeGrupo({
    required int grupoId,
    required int pagadorId,
    required String descricao,
    required int valor,
    required DateTime data,
    required Map<int, int> partes,
  }) => banco.transaction(() async {
    final soma = partes.values.fold(0, (a, b) => a + b);
    if (valor <= 0 || soma != valor || partes.values.any((v) => v < 0)) {
      throw const AlteracaoNaoPermitida('A divisão não fecha com o valor.');
    }
    final id = await banco
        .into(banco.pagamentosDeGrupo)
        .insert(
          PagamentosDeGrupoCompanion.insert(
            id: Value(novoId()),
            grupoId: grupoId,
            pagadorId: pagadorId,
            descricao: descricao,
            valor: valor,
            data: data,
          ),
        );
    for (final parte in partes.entries) {
      await banco
          .into(banco.partesDePagamento)
          .insert(
            PartesDePagamentoCompanion.insert(
              id: Value(novoId()),
              pagamentoId: id,
              pessoaId: parte.key,
              valor: parte.value,
            ),
          );
    }
  });

  Future<void> excluirPagamentoDeGrupo(int id) => (banco.delete(
    banco.pagamentosDeGrupo,
  )..where((p) => p.id.equals(id))).go();

  Stream<List<TransferenciaDeConta>> observarTransferencias() =>
      (banco.select(banco.transferencias)..orderBy([
            (t) => OrderingTerm.desc(t.data),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  Future<void> salvarTransferencia({
    int? id,
    required int? deContaId,
    required int? paraContaId,
    required int valor,
    required DateTime data,
    String? observacao,
  }) async {
    if (valor <= 0) {
      throw const AlteracaoNaoPermitida('Informe um valor.');
    }
    if (deContaId == null || paraContaId == null) {
      throw const AlteracaoNaoPermitida('Escolha as duas contas.');
    }
    if (deContaId == paraContaId) {
      throw const AlteracaoNaoPermitida(
        'A conta de origem e a de destino são a mesma.',
      );
    }
    final dados = TransferenciasCompanion(
      deContaId: Value(deContaId),
      paraContaId: Value(paraContaId),
      valor: Value(valor),
      data: Value(data),
      observacao: Value(observacao),
    );
    if (id == null) {
      await banco
          .into(banco.transferencias)
          .insert(dados.copyWith(id: Value(novoId())));
      return;
    }
    await (banco.update(
      banco.transferencias,
    )..where((t) => t.id.equals(id))).write(dados);
  }

  Future<void> excluirTransferencia(int id) =>
      (banco.delete(banco.transferencias)..where((t) => t.id.equals(id))).go();

  Stream<List<Investimento>> observarInvestimentos() => (banco.select(
    banco.investimentos,
  )..orderBy([(i) => OrderingTerm.asc(i.nome)])).watch();

  Stream<List<MovimentoDeInvestimento>> observarMovimentosDeInvestimento() =>
      (banco.select(banco.movimentosDeInvestimento)..orderBy([
            (m) => OrderingTerm.desc(m.data),
            (m) => OrderingTerm.desc(m.id),
          ]))
          .watch();

  Stream<List<ValorDeInvestimento>> observarValoresDeInvestimento() =>
      (banco.select(
        banco.valoresDeInvestimento,
      )..orderBy([(v) => OrderingTerm.asc(v.data)])).watch();

  /// Cria o investimento. O primeiro aporte entra junto, para o valor
  /// aplicado nunca ficar sem origem; [contaId] é a conta de onde saiu.
  Future<int> salvarInvestimento(
    InvestimentosCompanion dados, {
    int? id,
    int? aporteInicial,
    int? contaId,
  }) => banco.transaction(() async {
    final investimentoId = id ?? novoId();
    if (id == null) {
      await banco
          .into(banco.investimentos)
          .insert(dados.copyWith(id: Value(investimentoId)));
      if (aporteInicial != null && aporteInicial > 0) {
        await banco
            .into(banco.movimentosDeInvestimento)
            .insert(
              MovimentosDeInvestimentoCompanion.insert(
                id: Value(novoId()),
                investimentoId: investimentoId,
                valor: aporteInicial,
                data: dados.aplicadoEm.value,
                contaId: Value(contaId),
              ),
            );
      }
    } else {
      if (dados.aplicadoEm.present) {
        await _moverPrimeiroAporte(id, dados.aplicadoEm.value);
      }
      await (banco.update(
        banco.investimentos,
      )..where((i) => i.id.equals(id))).write(dados);
    }
    // Todo valor informado vira um ponto da evolução; informar de novo no
    // mesmo dia troca o ponto em vez de empilhar.
    final valor = dados.valorAtual.present ? dados.valorAtual.value : null;
    final dia = dados.atualizadoEm.present ? dados.atualizadoEm.value : null;
    if (valor != null && dia != null) {
      await _marcarValor(investimentoId, dia, valor);
    }
    return investimentoId;
  });

  /// Corrigir a data da aplicação leva junto o aporte daquele dia: é da data
  /// dele que o rendimento conta. Aportes de outros dias ficam.
  Future<void> _moverPrimeiroAporte(int id, DateTime data) async {
    final antes = await (banco.select(
      banco.investimentos,
    )..where((i) => i.id.equals(id))).getSingleOrNull();
    if (antes == null || antes.aplicadoEm == data) return;
    final aporte =
        await (banco.select(banco.movimentosDeInvestimento)
              ..where(
                (m) =>
                    m.investimentoId.equals(id) &
                    m.valor.isBiggerThanValue(0) &
                    m.data.equals(dataParaTexto(antes.aplicadoEm)),
              )
              ..orderBy([(m) => OrderingTerm.asc(m.id)])
              ..limit(1))
            .getSingleOrNull();
    if (aporte == null) return;
    await (banco.update(banco.movimentosDeInvestimento)
          ..where((m) => m.id.equals(aporte.id)))
        .write(MovimentosDeInvestimentoCompanion(data: Value(data)));
  }

  /// Guarda o ponto da evolução daquele dia, trocando o que já houver.
  Future<void> _marcarValor(int investimentoId, DateTime dia, int valor) async {
    await (banco.delete(banco.valoresDeInvestimento)..where(
          (v) =>
              v.investimentoId.equals(investimentoId) &
              v.data.equals(dataParaTexto(dia)),
        ))
        .go();
    await banco
        .into(banco.valoresDeInvestimento)
        .insert(
          ValoresDeInvestimentoCompanion.insert(
            id: Value(novoId()),
            investimentoId: investimentoId,
            data: dia,
            valor: valor,
          ),
        );
  }

  /// O valor informado já conta tudo até o dia dele. Um movimento lançado (ou
  /// apagado) nesse mesmo dia precisa entrar no valor, senão o resgate
  /// pareceria lucro e o aporte, prejuízo.
  Future<void> _ajustarValorDoDia(
    int investimentoId,
    DateTime dia,
    int diferenca,
  ) async {
    final investimento = await (banco.select(
      banco.investimentos,
    )..where((i) => i.id.equals(investimentoId))).getSingleOrNull();
    final valor = investimento?.valorAtual;
    if (valor == null || investimento?.atualizadoEm != dia) return;
    await _definirValor(
      investimentoId,
      dia,
      valor + diferenca < 0 ? 0 : valor + diferenca,
    );
  }

  Future<void> _definirValor(
    int investimentoId,
    DateTime dia,
    int valor,
  ) async {
    await (banco.update(
      banco.investimentos,
    )..where((i) => i.id.equals(investimentoId))).write(
      InvestimentosCompanion(
        valorAtual: Value(valor),
        atualizadoEm: Value(dia),
      ),
    );
    await _marcarValor(investimentoId, dia, valor);
  }

  /// Informa de uma vez quanto cada investimento vale em [dia].
  Future<void> informarValores(Map<int, int> valores, DateTime dia) =>
      banco.transaction(() async {
        for (final MapEntry(key: id, value: valor) in valores.entries) {
          await _definirValor(id, dia, valor);
        }
      });

  /// Aporte (valor positivo) ou resgate (negativo). O resgate pode passar do
  /// aplicado, porque leva o rendimento junto. Com [tudo], não sobra nada
  /// nele, mesmo que o valor líquido seja menor do que o estimado.
  Future<void> movimentarInvestimento({
    required int investimentoId,
    required int valor,
    required DateTime data,
    int? contaId,
    bool tudo = false,
  }) => banco.transaction(() async {
    if (valor == 0) throw const AlteracaoNaoPermitida('Informe um valor.');
    if (valor < 0) {
      final movimentos = await (banco.select(
        banco.movimentosDeInvestimento,
      )..where((m) => m.investimentoId.equals(investimentoId))).get();
      if (!movimentos.any((m) => m.valor > 0)) {
        throw const AlteracaoNaoPermitida('Não há nada aplicado.');
      }
    }
    await banco
        .into(banco.movimentosDeInvestimento)
        .insert(
          MovimentosDeInvestimentoCompanion.insert(
            id: Value(novoId()),
            investimentoId: investimentoId,
            valor: valor,
            data: data,
            contaId: Value(contaId),
          ),
        );
    if (tudo && valor < 0) {
      await _definirValor(investimentoId, data, 0);
    } else {
      await _ajustarValorDoDia(investimentoId, data, valor);
    }
  });

  Future<void> excluirMovimentoDeInvestimento(int id) =>
      banco.transaction(() async {
        final movimento = await (banco.select(
          banco.movimentosDeInvestimento,
        )..where((m) => m.id.equals(id))).getSingleOrNull();
        if (movimento == null) return;
        await (banco.delete(
          banco.movimentosDeInvestimento,
        )..where((m) => m.id.equals(id))).go();
        await _ajustarValorDoDia(
          movimento.investimentoId,
          movimento.data,
          -movimento.valor,
        );
      });

  Future<void> excluirInvestimento(int id) =>
      (banco.delete(banco.investimentos)..where((i) => i.id.equals(id))).go();

  Future<void> excluirEntrada(int id) =>
      (banco.delete(banco.entradas)..where((e) => e.id.equals(id))).go();

  Stream<List<Recebimento>> observarRecebimentos() =>
      banco.select(banco.recebimentos).watch();

  Stream<List<ParcelaDaCompra>> observarParcelas() => banco
      .select(banco.parcelas)
      .join([
        innerJoin(
          banco.compras,
          banco.compras.id.equalsExp(banco.parcelas.compraId),
        ),
      ])
      .watch()
      .map(
        (linhas) => [
          for (final linha in linhas)
            ParcelaDaCompra(
              parcela: linha.readTable(banco.parcelas),
              compra: linha.readTable(banco.compras),
            ),
        ],
      );

  Future<void> receberParte(
    int cobrancaId,
    int valor,
    DateTime data, {
    int? contaId,
  }) => banco.transaction(() async {
    final cobranca = await (banco.select(
      banco.cobrancas,
    )..where((c) => c.id.equals(cobrancaId))).getSingle();
    final soma = banco.recebimentos.valor.sum();
    final linha =
        await (banco.selectOnly(banco.recebimentos)
              ..addColumns([soma])
              ..where(banco.recebimentos.cobrancaId.equals(cobrancaId)))
            .getSingle();
    final saldo = cobranca.valor - (linha.read(soma) ?? 0).toInt();
    if (valor <= 0 || valor > saldo) {
      throw const AlteracaoNaoPermitida(
        'O valor precisa ser maior que zero e até o saldo.',
      );
    }
    await banco
        .into(banco.recebimentos)
        .insert(
          RecebimentosCompanion.insert(
            id: Value(novoId()),
            cobrancaId: cobrancaId,
            valor: valor,
            recebidoEm: data,
            contaId: Value(contaId),
          ),
        );
  });

  Stream<List<Anexo>> observarAnexos({int? boletoId, int? cobrancaId}) =>
      (banco.select(banco.anexos)..where(
            (a) => boletoId != null
                ? a.boletoId.equals(boletoId)
                : a.cobrancaId.equals(cobrancaId!),
          ))
          .watch();

  Future<void> anexar({
    int? boletoId,
    int? cobrancaId,
    required TipoDeAnexo tipo,
    required String nome,
    required Uint8List dados,
  }) async {
    if (dados.isEmpty || dados.length > tamanhoMaximoDoAnexo) {
      throw const AlteracaoNaoPermitida('O arquivo deve ter até 5 MB.');
    }
    await banco
        .into(banco.anexos)
        .insert(
          AnexosCompanion.insert(
            id: Value(novoId()),
            boletoId: Value(boletoId),
            cobrancaId: Value(cobrancaId),
            tipo: tipo,
            nome: nome.length > 160 ? nome.substring(nome.length - 160) : nome,
            dados: dados,
          ),
        );
  }

  Future<void> excluirAnexo(int id) =>
      (banco.delete(banco.anexos)..where((a) => a.id.equals(id))).go();
}

const tamanhoMaximoDoAnexo = 5 * 1024 * 1024;

const diasParaGuardarAnexos = 30;
