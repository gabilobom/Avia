import 'package:avia/core/documentos.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/bancos.dart';
import 'package:avia/dominio/estratificacao.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/servicos/backup.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'esquemas/schema.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<int> pessoa(String nome) =>
      banco.into(banco.pessoas).insert(PessoasCompanion.insert(nome: nome));

  test('cartão e conta ficam com a pessoa escolhida', () async {
    final ana = await pessoa('Ana');
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank da Ana',
        fechamento: 5,
        vencimento: 12,
        pessoaId: Value(ana),
      ),
    );
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Meu cartão',
        fechamento: 1,
        vencimento: 8,
      ),
    );
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú da Ana',
        banco: const Value('itau'),
        agencia: const Value('1234'),
        pessoaId: Value(ana),
      ),
    );

    final cartoes = await repositorio.observarCartoes().first;
    expect(
      cartoes.where((c) => c.pessoaId == ana).single.nome,
      'Nubank da Ana',
    );
    expect(cartoes.where((c) => c.pessoaId == null).single.nome, 'Meu cartão');
    final contas = await repositorio.observarContasBancarias().first;
    expect(contas.single.pessoaId, ana);
    expect(tipoDeBanco(contas.single.banco).nome, 'Itaú');
  });

  test('trocar o dono do cartão e da conta', () async {
    final ana = await pessoa('Ana');
    final bia = await pessoa('Bia');
    final conta = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Conta', pessoaId: Value(ana)),
    );
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion(pessoaId: Value(bia)),
      id: conta,
    );
    expect(
      (await repositorio.observarContasBancarias().first).single.pessoaId,
      bia,
    );
  });

  test('pessoa com cartão ou conta é desativada, não apagada', () async {
    final ana = await pessoa('Ana');
    final cartao = await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Cartão',
        fechamento: 5,
        vencimento: 12,
        pessoaId: Value(ana),
      ),
    );
    await repositorio.removerPessoa(ana);
    final guardada = await (banco.select(
      banco.pessoas,
    )..where((p) => p.id.equals(ana))).getSingle();
    expect(guardada.ativo, isFalse);
    expect(
      (await banco.select(banco.cartoesDeCredito).getSingle()).pessoaId,
      ana,
    );

    await repositorio.excluirCartao(cartao);
    final livre = await pessoa('Bia');
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Conta', pessoaId: Value(livre)),
    );
    await repositorio.removerPessoa(livre);
    expect(
      (await (banco.select(
        banco.pessoas,
      )..where((p) => p.id.equals(livre))).getSingle()).ativo,
      isFalse,
    );
  });

  test('backup guarda e restaura cartões e contas por pessoa', () async {
    final ana = await pessoa('Ana');
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Cartão',
        fechamento: 5,
        vencimento: 12,
        pessoaId: Value(ana),
      ),
    );
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Conta', pessoaId: Value(ana)),
    );
    final texto = await gerarBackup(banco, DateTime(2026, 12, 4));

    await banco.delete(banco.contasBancarias).go();
    await banco.delete(banco.cartoesDeCredito).go();
    final conteudo = lerBackup(texto, versaoAtual: banco.schemaVersion);
    await restaurarBackup(banco, conteudo);

    expect(
      (await banco.select(banco.cartoesDeCredito).getSingle()).pessoaId,
      ana,
    );
    expect(
      (await banco.select(banco.contasBancarias).getSingle()).nome,
      'Conta',
    );
  });

  test('migração da 12 mantém os cartões, sem dono', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final conexao = await verificador.schemaAt(12);
    conexao.rawDatabase
      ..execute("INSERT INTO pessoas (nome, eh_eu) VALUES ('Eu', 1)")
      ..execute(
        'INSERT INTO cartoes_de_credito (nome, fechamento, vencimento) '
        "VALUES ('Nubank', 5, 12)",
      );
    final migrado = Banco(conexao.newConnection());
    await verificador.migrateAndValidate(migrado, 18);
    final cartao = await migrado.select(migrado.cartoesDeCredito).getSingle();
    expect(cartao.nome, 'Nubank');
    expect(cartao.pessoaId, isNull);
    await migrado.close();
  });

  estratificacao();
}

void estratificacao() {
  late Banco banco;
  late Repositorio repositorio;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  test('fatura do cartão por pessoa, com parcelas', () async {
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    final cartao = await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank',
        fechamento: 5,
        vencimento: 12,
      ),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Geladeira',
        valorTotal: 20000,
        quantidade: 2,
        dataCompra: DateTime(2027, 1, 2),
        primeiroVencimento: DateTime(2027, 1, 12),
        partes: [Parte(pessoaId: ana, valor: 12000)],
        cartaoId: cartao,
      ),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Mercado',
        valorTotal: 5000,
        quantidade: 1,
        dataCompra: DateTime(2027, 1, 3),
        primeiroVencimento: DateTime(2027, 1, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );

    final eu = await (banco.select(
      banco.pessoas,
    )..where((p) => p.ehEu.equals(true))).getSingle();
    final faturas = estratificarFaturas(
      parcelas: await repositorio.observarParcelasDoCartao(cartao).first,
      cobrancas: await repositorio.observarCobrancas().first,
      eu: eu,
    );

    expect(faturas.map((f) => f.competencia), ['2027-01', '2027-02']);
    final janeiro = faturas.first;
    expect(janeiro.total, 10000 + 5000);
    expect(janeiro.partes.first.minha, isTrue);
    expect(janeiro.partes.first.total, 4000 + 5000);
    expect(janeiro.partes.last.pessoa?.nome, 'Ana');
    expect(janeiro.partes.last.total, 6000);
    expect(janeiro.partes.last.itens.single.titulo, 'Geladeira (1/2)');
    expect(faturas.last.total, 10000);
    expect(faturas.last.partes.last.itens.single.titulo, 'Geladeira (2/2)');
  });

  test('migração da 13 mantém as contas como pessoa física', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final conexao = await verificador.schemaAt(13);
    conexao.rawDatabase.execute(
      "INSERT INTO contas_bancarias (nome, banco) VALUES ('Itaú', 'itau')",
    );
    final migrado = Banco(conexao.newConnection());
    await verificador.migrateAndValidate(migrado, 18);
    final conta = await migrado.select(migrado.contasBancarias).getSingle();
    expect(conta.empresa, isFalse);
    expect(conta.tipo, 'corrente');
    expect(conta.documento, isNull);
    await migrado.close();
  });

  test('valida e formata CNPJ', () {
    expect(cnpjValido('11.222.333/0001-81'), isTrue);
    expect(cnpjValido('11222333000181'), isTrue);
    expect(cnpjValido('11.222.333/0001-80'), isFalse);
    expect(cnpjValido('11111111111111'), isFalse);
    expect(cnpjValido('123'), isFalse);
    expect(formatarCnpj('11222333000181'), '11.222.333/0001-81');
  });

  test('conta de empresa guarda o CNPJ e vai no backup', () async {
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Minha empresa',
        banco: const Value('inter'),
        tipo: const Value('poupanca'),
        empresa: const Value(true),
        documento: const Value('11.222.333/0001-81'),
      ),
    );
    final texto = await gerarBackup(banco, DateTime(2026, 12, 4));
    final lido = lerBackup(texto, versaoAtual: banco.schemaVersion);
    expect(lido.contas.single.empresa, isTrue);
    expect(lido.contas.single.tipo, 'poupanca');
    expect(lido.contas.single.documento, '11.222.333/0001-81');
  });
}
