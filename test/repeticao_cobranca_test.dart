import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repo;
  late int ingrid;

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    repo = Repositorio(banco);
    ingrid = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ingrid'));
  });
  tearDown(() => banco.close());

  Future<List<CobrancaDetalhada>> cobrancas() => repo.observarCobrancas().first;

  Future<void> criar({required bool mensal, int quantidade = 1}) =>
      repo.criarCompra(
        DadosCompra(
          descricao: 'Plano',
          valorTotal: 5000,
          quantidade: quantidade,
          dataCompra: DateTime(2026, 12, 1),
          primeiroVencimento: DateTime(2026, 12, 10),
          partes: [Parte(pessoaId: ingrid, valor: 5000)],
          mensal: mensal,
        ),
      );

  DadosCobranca dados(CobrancaDetalhada c, {int? valor, DateTime? venc}) =>
      DadosCobranca(
        descricao: c.compra.descricao,
        valor: valor ?? c.cobranca.valor,
        pessoaId: c.pessoa.id,
        dataCompra: c.compra.dataCompra,
        vencimento: venc ?? c.cobranca.vencimento,
        categoriaId: c.compra.categoriaId,
      );

  test('mensal: editar valor não interrompe as repetições', () async {
    await criar(mensal: true);
    await repo.gerarRecorrencias(DateTime(2026, 12, 4));
    var lista = await cobrancas();
    expect(lista.length, 2);
    await repo.atualizarCobranca(lista.first, dados(lista.first, valor: 6000));
    await repo.gerarRecorrencias(DateTime(2027, 2, 4));
    lista = await cobrancas();
    expect(lista.map((c) => c.parcela.competencia), [
      '2026-12',
      '2027-01',
      '2027-02',
      '2027-03',
    ]);
    final compra = await banco.select(banco.compras).getSingle();
    expect(compra.mensal, isTrue);
  });

  test('mensal: editar a última e mudar o vencimento', () async {
    await criar(mensal: true);
    await repo.gerarRecorrencias(DateTime(2026, 12, 4));
    var lista = await cobrancas();
    await repo.atualizarCobranca(
      lista.last,
      dados(lista.last, venc: DateTime(2027, 1, 20)),
    );
    await repo.gerarRecorrencias(DateTime(2027, 2, 4));
    lista = await cobrancas();
    expect(lista.length, 4);
    expect(lista.map((c) => c.parcela.numero), [1, 2, 3, 4]);
  });

  test('parcelado em 3x: editar uma parcela mantém as outras', () async {
    await criar(mensal: false, quantidade: 3);
    var lista = await cobrancas();
    expect(lista.length, 3);
    await repo.atualizarCobranca(lista[1], dados(lista[1], valor: 2000));
    lista = await cobrancas();
    expect(lista.length, 3);
    final compra = await banco.select(banco.compras).getSingle();
    expect(compra.qtdParcelas, 3);
  });

  test('21x de 185: editar uma parcela mantém as 21', () async {
    await repo.criarCompra(
      DadosCompra(
        descricao: 'Curso',
        valorTotal: 185 * 100 * 21,
        quantidade: 21,
        dataCompra: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 10),
        partes: [Parte(pessoaId: ingrid, valor: 185 * 100 * 21)],
      ),
    );
    var lista = await cobrancas();
    expect(lista.length, 21);
    for (final indice in [0, 5, 20]) {
      await repo.atualizarCobranca(
        lista[indice],
        dados(
          lista[indice],
          valor: 18500 + 100,
          venc: lista[indice].cobranca.vencimento.add(const Duration(days: 40)),
        ),
      );
      lista = await cobrancas();
      expect(lista.length, 21, reason: 'depois de editar a parcela $indice');
    }
    await repo.gerarRecorrencias(DateTime(2027, 6, 4));
    expect((await cobrancas()).length, 21);
    final compra = await banco.select(banco.compras).getSingle();
    expect(compra.qtdParcelas, 21);
  });

  test('de 1 parcela de 185 para 21 de 185', () async {
    await repo.criarCompra(
      DadosCompra(
        descricao: 'Curso',
        valorTotal: 18500,
        quantidade: 1,
        dataCompra: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 10),
        partes: [Parte(pessoaId: ingrid, valor: 18500)],
      ),
    );
    final primeira = (await cobrancas()).single;
    await repo.alterarParcelamento(
      primeira,
      quantidade: 21,
      igualarValor: false,
    );

    final lista = await cobrancas();
    expect(lista.length, 21);
    expect(lista.every((c) => c.cobranca.valor == 18500), isTrue);
    expect(lista.every((c) => c.pessoa.id == ingrid), isTrue);
    expect(lista.map((c) => c.parcela.numero), [
      for (var i = 1; i <= 21; i++) i,
    ]);
    expect(lista.first.parcela.competencia, '2026-12');
    expect(lista[1].parcela.competencia, '2027-01');
    expect(lista.last.parcela.competencia, '2028-08');
    expect(lista[1].cobranca.vencimento, DateTime(2027, 1, 10));
    final compra = await banco.select(banco.compras).getSingle();
    expect(compra.qtdParcelas, 21);
    expect(compra.valorTotal, 18500 * 21);
  });

  test('igualar o valor em todas as parcelas em aberto', () async {
    await repo.criarCompra(
      DadosCompra(
        descricao: 'Curso',
        valorTotal: 18500,
        quantidade: 21,
        dataCompra: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 10),
        partes: [Parte(pessoaId: ingrid, valor: 18500)],
      ),
    );
    var lista = await cobrancas();
    expect(lista.first.cobranca.valor, lessThan(1000));
    await repo.atualizarCobranca(lista.first, dados(lista.first, valor: 18500));
    await repo.alterarParcelamento(
      (await cobrancas()).first,
      quantidade: 21,
      igualarValor: true,
    );
    lista = await cobrancas();
    expect(lista.length, 21);
    expect(lista.every((c) => c.cobranca.valor == 18500), isTrue);
    expect(
      (await banco.select(banco.compras).getSingle()).valorTotal,
      18500 * 21,
    );
  });

  test('diminuir parcelas apaga as últimas, menos se já recebidas', () async {
    await repo.criarCompra(
      DadosCompra(
        descricao: 'Curso',
        valorTotal: 18500 * 21,
        quantidade: 21,
        dataCompra: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 10),
        partes: [Parte(pessoaId: ingrid, valor: 18500 * 21)],
      ),
    );
    var lista = await cobrancas();
    await repo.receberParte(
      lista[14].cobranca.id,
      lista[14].cobranca.valor,
      DateTime(2026, 12, 5),
    );
    await expectLater(
      repo.alterarParcelamento(
        lista.first,
        quantidade: 10,
        igualarValor: false,
      ),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    expect((await cobrancas()).length, 21);

    await repo.alterarParcelamento(
      lista.first,
      quantidade: 15,
      igualarValor: false,
    );
    lista = await cobrancas();
    expect(lista.length, 15);
    final compra = await banco.select(banco.compras).getSingle();
    expect(compra.qtdParcelas, 15);
    expect(compra.valorTotal, 18500 * 15);
  });

  test(
    'compra com 21 gravado mas só 1 parcela: salvar de novo recria as 21',
    () async {
      await criar(mensal: false, quantidade: 1);
      await (banco.update(banco.compras))
          .write(const ComprasCompanion(qtdParcelas: Value(21)));
      var lista = await cobrancas();
      expect(lista, hasLength(1));
      expect(lista.single.compra.qtdParcelas, 21);

      await repo.alterarParcelamento(
        lista.single,
        quantidade: 21,
        igualarValor: false,
      );
      lista = await cobrancas();
      expect(lista, hasLength(21));
      expect(lista.map((c) => c.cobranca.valor).toSet(), {5000});
      expect(lista.last.parcela.numero, 21);
    },
  );
}
