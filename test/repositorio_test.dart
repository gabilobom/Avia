import 'dart:io';

import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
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

  DadosCobranca dados(int pessoaId, int valor) => DadosCobranca(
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
    await repositorio.criarCobranca(dados(await criarPessoa(), 5000));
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
    await repositorio.criarCobranca(dados(pessoa, 5000));
    final atual = (await repositorio.observarCobrancas().first).single;

    await repositorio.atualizarCobranca(atual, dados(pessoa, 7000));

    final item = (await repositorio.observarCobrancas().first).single;
    expect(item.cobranca.valor, 7000);
    expect(item.compra.valorTotal, 7000);
    expect((await banco.select(banco.parcelas).getSingle()).valor, 7000);
  });

  test('excluir a cobrança apaga parcela e recebimentos', () async {
    await repositorio.criarCobranca(dados(await criarPessoa(), 5000));
    final item = (await repositorio.observarCobrancas().first).single;
    await repositorio.receberSaldo(item.cobranca.id, dia);

    await repositorio.excluirCobranca(item);

    expect(await banco.select(banco.parcelas).get(), isEmpty);
    expect(await banco.select(banco.cobrancas).get(), isEmpty);
    expect(await banco.select(banco.recebimentos).get(), isEmpty);
  });

  test('pessoa com histórico é desativada, sem histórico é apagada', () async {
    final comHistorico = await criarPessoa();
    await repositorio.criarCobranca(dados(comHistorico, 100));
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
