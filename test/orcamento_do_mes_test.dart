import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/financeiro.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;
  final hoje = DateTime(2026, 12, 29);
  final dezembro = DateTime(2026, 12);
  final janeiro = DateTime(2027);

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<Financas> financas(DateTime mes) async => financasDoMes(
    DadosFinanceiros(
      boletos: await repositorio.observarBoletos().first,
      cobrancas: const [],
      parcelas: await repositorio.observarParcelas().first,
      recebimentos: const [],
      entradas: const [],
      categorias: const [],
      cartoes: await repositorio.observarCartoes().first,
    ),
    mes,
  );

  Future<CartaoDeCredito> cartao({int? limite}) async {
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Neon',
        fechamento: 11,
        vencimento: 15,
        limite: Value(limite),
      ),
    );
    return (await repositorio.observarCartoes().first).single;
  }

  Future<Boleto> unico() => banco.select(banco.boletos).getSingle();

  test('conta de janeiro paga em dezembro pesa onde eu escolher', () async {
    final id = await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Habitação',
        valorCentavos: const Value(50300),
        vencimento: DateTime(2027, 1, 2),
        quemArca: QuemArca.eu,
      ),
    );
    await repositorio.definirPagamento(id, hoje);
    expect((await financas(janeiro)).meusGastos, 50300);
    expect((await financas(dezembro)).meusGastos, 0);

    await repositorio.definirPagamento(id, hoje, mesDoOrcamento: '2026-12');
    expect((await financas(janeiro)).meusGastos, 0);
    expect((await financas(dezembro)).meusGastos, 50300);
    expect((await financas(dezembro)).boletosPagos, 50300);

    // Desmarcar devolve ao mês do vencimento; desfazer traz a escolha.
    final paga = await unico();
    await repositorio.definirPagamento(id, null);
    expect((await financas(janeiro)).meusGastos, 50300);
    await repositorio.restaurarPagamento(paga);
    expect((await financas(dezembro)).meusGastos, 50300);
  });

  test('fatura paga adiantada leva as compras sem somar em dobro', () async {
    final neon = await cartao();
    for (final (valor, vence) in [
      (10000, DateTime(2026, 12, 15)),
      (20000, DateTime(2027, 1, 15)),
    ]) {
      await repositorio.criarCompra(
        DadosCompra(
          descricao: 'Mercado',
          valorTotal: valor,
          quantidade: 1,
          dataCompra: DateTime(2026, 12, 1),
          primeiroVencimento: vence,
          partes: const [],
          cartaoId: neon.id,
        ),
      );
    }
    await repositorio.gerarRecorrencias(hoje);
    final deJaneiro = (await banco.select(banco.boletos).get()).singleWhere(
      (b) => b.competencia == '2027-01',
    );
    await repositorio.definirPagamento(
      deJaneiro.id,
      hoje,
      mesDoOrcamento: '2026-12',
    );
    final dez = await financas(dezembro);
    expect(dez.fatura, 30000);
    expect(dez.faturaPaga, 20000);
    expect(dez.porCategoria.values.single, 30000);
    expect((await financas(janeiro)).fatura, 0);
  });

  test('fatura só pelo total entra nas finanças e continua lá', () async {
    final neon = await cartao();
    await repositorio.lancarFatura(
      cartao: neon,
      competencia: '2027-01',
      valor: 123456,
    );
    await repositorio.gerarRecorrencias(hoje);
    var fatura = await unico();
    expect(fatura.valorCentavos, 123456);
    expect(fatura.vencimento, DateTime(2027, 1, 15));
    expect((await financas(janeiro)).fatura, 123456);

    // Lançar de novo corrige, não duplica.
    await repositorio.lancarFatura(
      cartao: neon,
      competencia: '2027-01',
      valor: 100000,
      pagoEm: hoje,
    );
    fatura = await unico();
    expect(fatura.valorCentavos, 100000);
    expect(fatura.pagoEm, hoje);
    await expectLater(
      () => repositorio.lancarFatura(
        cartao: neon,
        competencia: '2027-01',
        valor: 1,
      ),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );

    await repositorio.definirPagamento(fatura.id, null);
    await repositorio.lancarFatura(
      cartao: neon,
      competencia: '2027-01',
      valor: null,
    );
    await repositorio.gerarRecorrencias(hoje);
    expect(await banco.select(banco.boletos).get(), isEmpty);
  });
}
