import 'dart:io';

import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;
  final dia = DateTime(2026, 12, 5);

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<int> criarPessoa() async {
    await repositorio.salvarPessoa(nome: 'Ana');
    final pessoas = await repositorio.observarPessoas().first;
    return pessoas.singleWhere((p) => !p.ehEu).id;
  }

  DadosCompra compra(List<Parte> partes, int total, {int parcelas = 1}) =>
      DadosCompra(
        descricao: 'Mercado',
        valorTotal: total,
        quantidade: parcelas,
        dataCompra: dia,
        primeiroVencimento: dia,
        partes: partes,
      );

  DadosCompra simples(int pessoaId, int valor) =>
      compra([Parte(pessoaId: pessoaId, valor: valor)], valor);

  DadosCobranca edicao(int pessoaId, int valor) => DadosCobranca(
    descricao: 'Mercado',
    valor: valor,
    pessoaId: pessoaId,
    dataCompra: dia,
    vencimento: dia,
  );

  test('começa só com a pessoa Eu, que não pode ser removida', () async {
    final eu = (await repositorio.observarPessoas().first).single;
    await repositorio.removerPessoa(eu.id);

    final depois = (await repositorio.observarPessoas().first).single;
    expect(depois.ehEu, isTrue);
    expect(depois.ativo, isTrue);
  });

  test('recebe o saldo uma única vez e permite desfazer', () async {
    await repositorio.criarCompra(simples(await criarPessoa(), 5000));
    final id = (await repositorio.observarCobrancas().first).single.cobranca.id;

    await repositorio.receberSaldo(id, dia);
    await repositorio.receberSaldo(id, dia);
    var item = (await repositorio.observarCobrancas().first).single;
    expect(item.recebido, 5000);
    expect(item.saldo, 0);

    await repositorio.desfazerRecebimentos(id);
    item = (await repositorio.observarCobrancas().first).single;
    expect(item.saldo, 5000);
  });

  test('edita a cobrança, a parcela e a compra juntas', () async {
    final pessoa = await criarPessoa();
    await repositorio.criarCompra(simples(pessoa, 5000));
    final atual = (await repositorio.observarCobrancas().first).single;

    await repositorio.atualizarCobranca(atual, edicao(pessoa, 7000));

    final item = (await repositorio.observarCobrancas().first).single;
    expect(item.cobranca.valor, 7000);
    expect(item.compra.valorTotal, 7000);
    expect((await banco.select(banco.parcelas).getSingle()).valor, 7000);
  });

  test('excluir a cobrança apaga parcela e recebimentos', () async {
    await repositorio.criarCompra(simples(await criarPessoa(), 5000));
    final item = (await repositorio.observarCobrancas().first).single;
    await repositorio.receberSaldo(item.cobranca.id, dia);

    await repositorio.excluirCobranca(item);

    expect(await banco.select(banco.parcelas).get(), isEmpty);
    expect(await banco.select(banco.cobrancas).get(), isEmpty);
    expect(await banco.select(banco.recebimentos).get(), isEmpty);
  });

  test('pessoa com histórico é desativada, sem histórico é apagada', () async {
    final comHistorico = await criarPessoa();
    await repositorio.criarCompra(simples(comHistorico, 100));
    await repositorio.salvarPessoa(nome: 'Beto');
    final beto = (await repositorio.observarPessoas().first).singleWhere(
      (p) => p.nome == 'Beto',
    );

    await repositorio.removerPessoa(comHistorico);
    await repositorio.removerPessoa(beto.id);

    final pessoas = await repositorio.observarPessoas().first;
    expect(pessoas.singleWhere((p) => p.id == comHistorico).ativo, isFalse);
    expect(pessoas.where((p) => p.id == beto.id), isEmpty);
  });

  test('parcela a compra e preserva a parte própria ao editar', () async {
    final pessoa = await criarPessoa();
    await repositorio.criarCompra(
      compra([Parte(pessoaId: pessoa, valor: 6000)], 9000, parcelas: 3),
    );
    var itens = await repositorio.observarCobrancas().first;

    expect(itens.map((c) => c.cobranca.valor), [2000, 2000, 2000]);
    expect(itens.first.titulo, 'Mercado (1/3)');
    expect(itens.last.cobranca.vencimento, DateTime(2027, 2, 5));

    await repositorio.atualizarCobranca(itens.first, edicao(pessoa, 2500));
    itens = await repositorio.observarCobrancas().first;
    final editada = itens.singleWhere((c) => c.parcela.numero == 1);

    expect(editada.compra.valorTotal, 9500);
    expect(editada.parcela.valor, 3500);

    await repositorio.excluirCobranca(editada);
    expect(await banco.select(banco.compras).get(), hasLength(1));
    expect(await banco.select(banco.parcelas).get(), hasLength(3));

    await repositorio.excluirCompra(editada.compra.id);
    expect(await banco.select(banco.parcelas).get(), isEmpty);
    expect(await banco.select(banco.cobrancas).get(), isEmpty);
  });

  test('não troca pessoa nem reduz valor abaixo do recebido', () async {
    final ana = await criarPessoa();
    await repositorio.salvarPessoa(nome: 'Beto');
    final beto = (await repositorio.observarPessoas().first)
        .singleWhere((p) => p.nome == 'Beto')
        .id;
    await repositorio.criarCompra(simples(ana, 5000));
    var item = (await repositorio.observarCobrancas().first).single;
    await repositorio.receberSaldo(item.cobranca.id, dia);

    await expectLater(
      repositorio.atualizarCobranca(item, edicao(beto, 5000)),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    await expectLater(
      repositorio.atualizarCobranca(item, edicao(ana, 4999)),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    await repositorio.atualizarCobranca(item, edicao(ana, 6000));

    item = (await repositorio.observarCobrancas().first).single;
    expect(item.pessoa.id, ana);
    expect(item.saldo, 1000);
  });

  test('mantém uma única chave Pix padrão', () async {
    for (final apelido in ['A', 'B']) {
      await repositorio.salvarChave(
        apelido: apelido,
        tipo: 'E-mail',
        chave: 'teste@exemplo.com',
        padrao: true,
      );
    }
    final chaves = await repositorio.observarChaves().first;

    expect(chaves.where((c) => c.padrao).single.apelido, 'B');
  });

  test('os dados continuam depois de reabrir o banco', () async {
    final pasta = await Directory.systemTemp.createTemp('avia');
    final arquivo = File('${pasta.path}/avia.sqlite');
    var emDisco = Banco(NativeDatabase(arquivo));
    await Repositorio(emDisco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Água',
        vencimento: dia,
        quemArca: QuemArca.familia,
      ),
    );
    await emDisco.close();

    emDisco = Banco(NativeDatabase(arquivo));
    final itens = await Repositorio(emDisco).observarBoletos().first;

    expect(itens.single.boleto.descricao, 'Água');
    expect(itens.single.boleto.vencimento, dia);
    expect(await emDisco.select(emDisco.pessoas).get(), hasLength(1));
    await emDisco.close();
    await pasta.delete(recursive: true);
  });
}
