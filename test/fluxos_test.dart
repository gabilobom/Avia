import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/comprometido.dart';
import 'package:avia/dominio/contas.dart';
import 'package:avia/dominio/financeiro.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/servicos/backup.dart';
import 'package:avia/telas/comum/campo_conta.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;
  final hoje = DateTime(2027, 3, 10);
  final mes = DateTime(2027, 3);

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<List<Boleto>> faturas() =>
      (banco.select(banco.boletos)
            ..where((b) => b.cartaoId.isNotNull())
            ..orderBy([(b) => OrderingTerm.asc(b.competencia)]))
          .get();

  Future<DadosFinanceiros> dados() async => DadosFinanceiros(
    boletos: await repositorio.observarBoletos().first,
    cobrancas: await repositorio.observarCobrancas().first,
    parcelas: await repositorio.observarParcelas().first,
    recebimentos: await repositorio.observarRecebimentos().first,
    entradas: await repositorio.observarEntradas().first,
    categorias: await repositorio.observarCategorias().first,
    cartoes: await repositorio.observarCartoes().first,
    pagamentosDeGrupo: await repositorio.observarPagamentosDeGrupo().first,
    movimentosDeReserva: await repositorio.observarMovimentosDeReserva().first,
    eu: (await repositorio.observarPessoas().first)
        .where((p) => p.ehEu)
        .firstOrNull
        ?.id,
  );

  Future<int> meuCartao({int fechamento = 5, int vencimento = 12}) =>
      repositorio.salvarCartao(
        CartoesDeCreditoCompanion.insert(
          nome: 'Nubank',
          fechamento: fechamento,
          vencimento: vencimento,
        ),
      );

  test('compra que é toda minha entra na fatura sem cobrar ninguém', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Tênis',
        valorTotal: 24000,
        quantidade: 2,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);

    expect(await banco.select(banco.cobrancas).get(), isEmpty);
    final geradas = await faturas();
    expect(geradas.map((f) => f.competencia), ['2027-03', '2027-04']);
    expect(geradas.map((f) => f.valorCentavos), [12000, 12000]);

    final f = financasDoMes(await dados(), mes);
    expect(f.fatura, 12000);
    expect(f.minhaParteNoCartao, 12000);
    expect(f.reembolsavelDoCartao, 0);
  });

  test('assinatura só minha gera o mês seguinte sozinha', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Streaming',
        valorTotal: 3990,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 1),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        mensal: true,
        cartaoId: cartao,
      ),
    );

    await repositorio.gerarRecorrencias(hoje);
    expect(await banco.select(banco.parcelas).get(), hasLength(2));

    await repositorio.gerarRecorrencias(DateTime(2027, 4, 1));
    final parcelas = await (banco.select(
      banco.parcelas,
    )..orderBy([(p) => OrderingTerm.asc(p.numero)])).get();
    expect(parcelas.map((p) => p.competencia), [
      '2027-03',
      '2027-04',
      '2027-05',
    ]);
    expect(parcelas.every((p) => p.valor == 3990), isTrue);
  });

  test('cartão de outra pessoa não vira conta minha a pagar', () async {
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    final cartao = await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Cartão da Ana',
        fechamento: 5,
        vencimento: 12,
        pessoaId: Value(ana),
      ),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Farmácia',
        valorTotal: 5000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);

    expect(await faturas(), isEmpty);
    final f = financasDoMes(await dados(), mes);
    expect(f.fatura, 0);
    expect(f.meusGastos, 0);
  });

  test('cartão sem compra no mês não gera fatura vazia', () async {
    await meuCartao();
    await repositorio.gerarRecorrencias(hoje);
    expect(await faturas(), isEmpty);
  });

  test('fatura aberta que ficou sem compra sai da lista', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Mercado',
        valorTotal: 5000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);
    expect(await faturas(), hasLength(1));

    await banco.delete(banco.compras).go();
    await repositorio.gerarRecorrencias(hoje);
    expect(await faturas(), isEmpty);
  });

  test('a fatura digitada à mão vale nas duas telas', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Mercado',
        valorTotal: 5000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);
    final fatura = (await faturas()).single;
    await (banco.update(
      banco.boletos,
    )..where((b) => b.id.equals(fatura.id))).write(
      const BoletosCompanion(
        valorCentavos: Value(7300),
        valorDigitado: Value(true),
      ),
    );

    final f = financasDoMes(await dados(), mes);
    expect(f.fatura, 7300);
  });

  test('a sobra do mês é o salário menos o que é meu', () async {
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
      tipo: TipoDeEntrada.salario,
    );
    final minha = await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(20000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.eu,
      ),
    );
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Internet da mãe',
        valorCentavos: const Value(10000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.familia,
        responsavelId: Value(ana),
      ),
    );

    final antes = financasDoMes(await dados(), mes);
    // A conta da família é da família: não desconta da minha sobra.
    expect(antes.saldoPrevisto, 280000);

    // Pagar não muda a sobra: o dinheiro ia sair de qualquer jeito.
    await repositorio.definirPagamento(minha, hoje);
    final depoisDePagar = financasDoMes(await dados(), mes);
    expect(depoisDePagar.saldoPrevisto, 280000);
    expect(depoisDePagar.boletosPagos, 20000);

    // Receber o salário também não muda: ele já estava contado.
    final entrada = await banco.select(banco.entradas).getSingle();
    await repositorio.marcarEntradaRecebida(entrada.id, hoje);
    final depoisDeReceber = financasDoMes(await dados(), mes);
    expect(depoisDeReceber.saldoPrevisto, 280000);
    expect(depoisDeReceber.entradasRecebidas, 300000);
    expect(depoisDeReceber.saldoRealizado, 280000);
  });

  test('a conta bancária mostra o saldo do que já entrou e saiu', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú',
        saldoInicial: const Value(100000),
      ),
    );
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
      contaId: Value(contaId),
      recebidoEm: Value(DateTime(2027, 3, 5)),
    );
    await repositorio.salvarEntrada(
      descricao: 'Bônus que ainda não caiu',
      valor: 50000,
      data: DateTime(2027, 3, 28),
      contaId: Value(contaId),
    );
    final boleto = await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(20000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.eu,
        contaId: Value(contaId),
      ),
    );

    Future<SaldoDaConta> saldo() async => saldoDaConta(
      conta: (await repositorio.observarContasBancarias().first).single,
      entradas: await repositorio.observarEntradas().first,
      boletos: await repositorio.observarBoletos().first,
      parcelas: await repositorio.observarParcelas().first,
    );

    // A conta em aberto e a entrada que não caiu ficam de fora.
    expect((await saldo()).saldo, 400000);

    await repositorio.definirPagamento(boleto, hoje);
    expect((await saldo()).saldo, 380000);

    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Feira no débito',
        valorTotal: 8000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 6),
        primeiroVencimento: DateTime(2027, 3, 6),
        partes: const [],
        contaId: contaId,
      ),
    );
    expect((await saldo()).saldo, 372000);
  });

  test('conta sem saldo e sem movimento não mostra saldo', () async {
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Nova'),
    );
    final conta = (await repositorio.observarContasBancarias().first).single;
    final saldo = saldoDaConta(
      conta: conta,
      entradas: const [],
      boletos: const [],
      parcelas: const [],
    );
    expect(saldo.informado, isFalse);
  });

  test('a fatura já vem na conta de débito do cartão', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Itaú'),
    );
    final cartao = await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank',
        fechamento: 5,
        vencimento: 12,
        contaId: Value(contaId),
      ),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Mercado',
        valorTotal: 5000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);
    expect((await faturas()).single.contaId, contaId);

    // Conta escolhida na própria fatura não volta para a do cartão.
    final outra = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Nubank conta'),
    );
    await (banco.update(banco.boletos)..where((b) => b.cartaoId.equals(cartao)))
        .write(BoletosCompanion(contaId: Value(outra)));
    await repositorio.gerarRecorrencias(hoje);
    expect((await faturas()).single.contaId, outra);
  });

  test('divisão em partes continua fechando com o total', () async {
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Geladeira',
        valorTotal: 30000,
        quantidade: 3,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: [Parte(pessoaId: ana, valor: 10000)],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);

    final f = financasDoMes(await dados(), mes);
    expect(f.fatura, 10000);
    expect(f.reembolsavelDoCartao, 3334);
    expect(f.minhaParteNoCartao, 6666);
  });
  test('o reembolso da divisão volta para a conta', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú',
        saldoInicial: const Value(100000),
      ),
    );
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Mercado dividido',
        valorTotal: 30000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 6),
        primeiroVencimento: DateTime(2027, 3, 6),
        partes: [Parte(pessoaId: ana, valor: 15000)],
        contaId: contaId,
      ),
    );

    Future<SaldoDaConta> saldo() async => saldoDaConta(
      conta: (await repositorio.observarContasBancarias().first).single,
      entradas: await repositorio.observarEntradas().first,
      boletos: await repositorio.observarBoletos().first,
      parcelas: await repositorio.observarParcelas().first,
      recebimentos: await repositorio.observarRecebimentos().first,
    );

    // Saiu tudo da minha conta: o dinheiro da Ana ainda não voltou.
    expect((await saldo()).saldo, 70000);

    final cobranca = await banco.select(banco.cobrancas).getSingle();
    await repositorio.receberSaldo(cobranca.id, hoje, contaId: contaId);
    expect((await saldo()).saldo, 85000);
  });

  test('transferência anda entre as contas e não é gasto', () async {
    final corrente = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Corrente',
        saldoInicial: const Value(100000),
      ),
    );
    final poupanca = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Poupança',
        saldoInicial: const Value(0),
      ),
    );
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
    );
    await repositorio.salvarTransferencia(
      deContaId: corrente,
      paraContaId: poupanca,
      valor: 40000,
      data: DateTime(2027, 3, 7),
    );

    Future<Map<String, int>> saldos() async {
      final contas = await repositorio.observarContasBancarias().first;
      final transferencias = await repositorio.observarTransferencias().first;
      return {
        for (final conta in contas)
          conta.nome: saldoDaConta(
            conta: conta,
            entradas: await repositorio.observarEntradas().first,
            boletos: await repositorio.observarBoletos().first,
            parcelas: await repositorio.observarParcelas().first,
            transferencias: transferencias,
          ).saldo,
      };
    }

    expect(await saldos(), {'Corrente': 60000, 'Poupança': 40000});
    // Mudar de conta não é gasto: a sobra do mês fica igual.
    expect(financasDoMes(await dados(), mes).saldoPrevisto, 300000);

    // Transferir para a mesma conta não é transferência.
    await expectLater(
      repositorio.salvarTransferencia(
        deContaId: corrente,
        paraContaId: corrente,
        valor: 100,
        data: hoje,
      ),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
  });

  test('guardar na reserva sai da conta e aparece na sobra livre', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú',
        saldoInicial: const Value(100000),
      ),
    );
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
    );
    final reserva = await repositorio.salvarReserva(nome: 'Emergência');
    await repositorio.movimentarReserva(
      reserva,
      50000,
      DateTime(2027, 3, 8),
      contaId: contaId,
    );

    final f = financasDoMes(await dados(), mes);
    // Guardar não é gasto, então a sobra não muda; o que muda é o que
    // está livre.
    expect(f.saldoPrevisto, 300000);
    expect(f.guardado, 50000);
    expect(f.sobraLivre, 250000);

    final saldo = saldoDaConta(
      conta: (await repositorio.observarContasBancarias().first).single,
      entradas: await repositorio.observarEntradas().first,
      boletos: await repositorio.observarBoletos().first,
      parcelas: await repositorio.observarParcelas().first,
      reservas: await repositorio.observarMovimentosDeReserva().first,
    );
    expect(saldo.saldo, 50000);
  });

  test('retirar da reserva não aumenta a sobra livre', () async {
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
    );
    final reserva = await repositorio.salvarReserva(nome: 'Emergência');
    await repositorio.movimentarReserva(reserva, 20000, DateTime(2027, 2, 8));
    await repositorio.movimentarReserva(reserva, -20000, DateTime(2027, 3, 8));

    final f = financasDoMes(await dados(), mes);
    // Retirada é dinheiro que já estava contado quando entrou: ela desfaz o
    // que foi guardado, não é entrada nova.
    expect(f.guardado, -20000);
    expect(f.sobraLivre, 300000);
    expect(f.saldoPrevisto, 300000);
  });

  test('boleto pago com multa conta o valor que saiu de verdade', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú',
        saldoInicial: const Value(100000),
      ),
    );
    final boleto = await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(20000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.eu,
        contaId: Value(contaId),
      ),
    );
    await repositorio.definirPagamento(
      boleto,
      hoje,
      valorPago: const Value(21500),
    );

    final f = financasDoMes(await dados(), mes);
    expect(f.boletosPagos, 21500);
    expect(f.meusGastos, 21500);

    final saldo = saldoDaConta(
      conta: (await repositorio.observarContasBancarias().first).single,
      entradas: await repositorio.observarEntradas().first,
      boletos: await repositorio.observarBoletos().first,
      parcelas: await repositorio.observarParcelas().first,
    );
    expect(saldo.saldo, 78500);

    // Desmarcar o pagamento limpa o valor pago: ele não vale mais nada.
    await repositorio.definirPagamento(boleto, null);
    final depois = await banco.select(banco.boletos).getSingle();
    expect(depois.valorPago, isNull);
  });

  test('a fatura só entra no realizado depois de paga', () async {
    final cartao = await meuCartao();
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
      recebidoEm: Value(DateTime(2027, 3, 5)),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Tênis',
        valorTotal: 12000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);

    final antes = financasDoMes(await dados(), mes);
    expect(antes.saldoPrevisto, 288000);
    // A fatura está em aberto: não aconteceu nada ainda.
    expect(antes.faturaPaga, 0);
    expect(antes.saldoRealizado, 300000);

    final fatura = (await faturas()).first;
    await repositorio.definirPagamento(fatura.id, hoje);
    final depois = financasDoMes(await dados(), mes);
    expect(depois.faturaPaga, 12000);
    expect(depois.saldoRealizado, 288000);
    expect(depois.saldoPrevisto, 288000);
  });

  test(
    'fatura paga sem compras lançadas entra na sobra pelo valor pago',
    () async {
      final cartao = await meuCartao();
      await banco
          .into(banco.boletos)
          .insert(
            BoletosCompanion.insert(
              descricao: 'Fatura',
              quemArca: QuemArca.eu,
              vencimento: DateTime(2027, 3, 10),
              valorCentavos: const Value(800000),
              cartaoId: Value(cartao),
              competencia: const Value('2027-03'),
              pagoEm: Value(DateTime(2027, 3, 9)),
            ),
          );
      final f = financasDoMes(await dados(), mes);
      expect(f.fatura, 800000);
      expect(f.faturaPaga, 800000);
      expect(f.saldoPrevisto, -800000);
    },
  );

  test('gasto de grupo pago por outra pessoa entra pela minha parte', () async {
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    final eu = (await repositorio.observarPessoas().first)
        .firstWhere((p) => p.ehEu)
        .id;
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
    );
    final grupo = await repositorio.salvarGrupo(
      nome: 'Viagem',
      cotasPorPessoa: {eu: 1, ana: 1},
    );
    await repositorio.registrarPagamentoDeGrupo(
      grupoId: grupo,
      pagadorId: ana,
      descricao: 'Hospedagem',
      valor: 60000,
      data: DateTime(2027, 3, 6),
      partes: {eu: 30000, ana: 30000},
    );

    final f = financasDoMes(await dados(), mes);
    // A Ana pagou, mas metade é minha: antes isso não aparecia em lugar
    // nenhum das finanças.
    expect(f.comprasSemCartao, 30000);
    expect(f.minhaParteNosRateios, 30000);
    expect(f.saldoPrevisto, 270000);
  });
  test('backup abre com transferência de conta apagada', () async {
    final a = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'A'),
    );
    final b = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'B'),
    );
    await repositorio.salvarTransferencia(
      deContaId: a,
      paraContaId: b,
      valor: 1000,
      data: DateTime(2027, 3, 7),
    );
    // Apagar a conta deixa o lado dela nulo. Com as duas apagadas os dois
    // lados ficam nulos, e isso não pode invalidar o backup inteiro.
    await repositorio.excluirContaBancaria(a);
    await repositorio.excluirContaBancaria(b);

    final texto = await gerarBackup(banco, hoje);
    final lido = lerBackup(texto, versaoAtual: banco.schemaVersion);
    expect(lido.transferencias, hasLength(1));
    expect(lido.transferencias.single.valor, 1000);
  });
  test('a conta que se repete continua saindo da mesma conta', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Itaú'),
    );
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(20000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.eu,
        contaId: Value(contaId),
      ),
      repetirTodoMes: true,
      hoje: hoje,
    );
    await repositorio.gerarRecorrencias(DateTime(2027, 4, 10));

    final boletos = await (banco.select(
      banco.boletos,
    )..orderBy([(b) => OrderingTerm.asc(b.vencimento)])).get();
    // O gerador cria os meses à frente; todos saem da mesma conta.
    expect(boletos.length, greaterThan(1));
    expect(boletos.map((b) => b.contaId), everyElement(contaId));
  });
  test('o salário que se repete continua caindo na mesma conta', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Itaú'),
    );
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
      tipo: TipoDeEntrada.salario,
      repetir: true,
      contaId: Value(contaId),
    );
    await repositorio.gerarRecorrencias(hoje);

    final entradas = await banco.select(banco.entradas).get();
    expect(entradas.length, greaterThan(1));
    expect(entradas.map((e) => e.contaId), everyElement(contaId));
  });
  test('reserva com dinheiro não sai sem retirar antes', () async {
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú',
        saldoInicial: const Value(100000),
      ),
    );
    final reserva = await repositorio.salvarReserva(nome: 'Emergência');
    await repositorio.movimentarReserva(
      reserva,
      50000,
      DateTime(2027, 3, 8),
      contaId: contaId,
    );

    // Se a reserva saísse, a saída da conta iria junto e o Itaú voltaria a
    // 100.000 como se o dinheiro tivesse voltado.
    await expectLater(
      repositorio.excluirReserva(reserva),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );

    await repositorio.movimentarReserva(
      reserva,
      -50000,
      DateTime(2027, 3, 9),
      contaId: contaId,
    );
    await repositorio.excluirReserva(reserva);
    expect(await banco.select(banco.reservas).get(), isEmpty);
  });
  test('a fatura aberta segue a conta de débito do cartão', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Tênis',
        valorTotal: 12000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    await repositorio.gerarRecorrencias(hoje);
    expect((await faturas()).single.contaId, isNull);

    // Liga o débito automático depois que a fatura já existe.
    final contaId = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Itaú'),
    );
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion(contaId: Value(contaId)),
      id: cartao,
    );
    await repositorio.gerarRecorrencias(hoje);
    expect((await faturas()).single.contaId, contaId);
  });
  test('a conta principal é a única e vira o palpite do reembolso', () async {
    final itau = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Itaú'),
    );
    final nubank = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Nubank'),
    );
    Future<List<ContaBancaria>> contas() =>
        repositorio.observarContasBancarias().first;

    // Com duas contas e nenhuma principal, não há palpite honesto.
    expect(contaProvavel(await contas()), isNull);

    await repositorio.salvarContaBancaria(
      const ContasBancariasCompanion(principal: Value(true)),
      id: itau,
    );
    expect(contaProvavel(await contas()), itau);

    // Marcar outra desmarca a primeira: só uma é principal.
    await repositorio.salvarContaBancaria(
      const ContasBancariasCompanion(principal: Value(true)),
      id: nubank,
    );
    final depois = await contas();
    expect(depois.where((c) => c.principal).map((c) => c.id), [nubank]);
    expect(contaProvavel(depois), nubank);
    // A conta do gasto continua mandando mais que a principal.
    expect(contaProvavel(depois, preferida: itau), itau);
  });
  test('estorno abate a fatura e a categoria sem apagar a compra', () async {
    final cartao = await meuCartao();
    final categoria = await repositorio.salvarCategoria(nome: 'Roupas');
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Tênis',
        valorTotal: 24000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
        categoriaId: categoria,
      ),
    );
    final compra = await banco.select(banco.compras).getSingle();
    await repositorio.estornarCompra(
      compra,
      valor: 9000,
      data: DateTime(2027, 3, 8),
    );
    await repositorio.gerarRecorrencias(hoje);

    // A compra original continua lá, mais um crédito de 90,00.
    expect(await banco.select(banco.compras).get(), hasLength(2));
    expect((await faturas()).single.valorCentavos, 15000);

    final f = financasDoMes(await dados(), mes);
    expect(f.fatura, 15000);
    expect(f.porCategoria['Roupas'], 15000);
  });

  test('estorno maior que a fatura não deixa fatura negativa', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Camisa',
        valorTotal: 10000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    final compra = await banco.select(banco.compras).getSingle();
    await repositorio.estornarCompra(compra, valor: 10000, data: hoje);
    await repositorio.gerarRecorrencias(hoje);

    expect((await faturas()).single.valorCentavos, 0);
    expect(financasDoMes(await dados(), mes).fatura, 0);
    // O backup também aceita o crédito.
    final texto = await gerarBackup(banco, hoje);
    lerBackup(texto, versaoAtual: banco.schemaVersion);
  });

  test('estornos somados nunca passam do valor da compra', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Camisa',
        valorTotal: 10000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    final compra = await banco.select(banco.compras).getSingle();
    await repositorio.estornarCompra(compra, valor: 6000, data: hoje);
    expect(await repositorio.valorJaEstornado(compra.id), 6000);

    // Mais 60,00 passaria dos 100,00 da compra.
    await expectLater(
      repositorio.estornarCompra(compra, valor: 6000, data: hoje),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    // Os 40,00 que faltam passam.
    await repositorio.estornarCompra(compra, valor: 4000, data: hoje);
    await expectLater(
      repositorio.estornarCompra(compra, valor: 100, data: hoje),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    expect(await repositorio.valorJaEstornado(compra.id), 10000);

    // Apagar a compra leva os créditos junto.
    await repositorio.excluirCompra(compra.id);
    expect(await banco.select(banco.compras).get(), isEmpty);
    await repositorio.gerarRecorrencias(hoje);
    expect((await faturas()).every((f) => f.valorCentavos == 0), isTrue);
  });

  test('o vínculo do estorno sobrevive ao backup', () async {
    final cartao = await meuCartao();
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Camisa',
        valorTotal: 10000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: const [],
        cartaoId: cartao,
      ),
    );
    final compra = await banco.select(banco.compras).getSingle();
    await repositorio.estornarCompra(compra, valor: 6000, data: hoje);
    await repositorio.estornarCompra(compra, valor: 4000, data: hoje);
    // O vínculo sobrevive ao backup.
    final texto = await gerarBackup(banco, hoje);
    final lido = lerBackup(texto, versaoAtual: banco.schemaVersion);
    expect(lido.compras.where((c) => c.estornoDeId == compra.id), hasLength(2));
  });

  test('compra dividida com outras pessoas não aceita estorno solto', () async {
    final cartao = await meuCartao();
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Jantar',
        valorTotal: 20000,
        quantidade: 1,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: [Parte(pessoaId: ana, valor: 10000)],
        cartaoId: cartao,
      ),
    );
    final compra = await banco.select(banco.compras).getSingle();
    await expectLater(
      repositorio.estornarCompra(compra, valor: 5000, data: hoje),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    await expectLater(
      repositorio.estornarCompra(compra, valor: 30000, data: hoje),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
  });
  test(
    'antecipar traz as parcelas que faltam para a fatura de agora',
    () async {
      final cartao = await meuCartao();
      await repositorio.criarCompra(
        DadosCompra(
          descricao: 'Geladeira',
          valorTotal: 30000,
          quantidade: 3,
          dataCompra: DateTime(2027, 3, 2),
          primeiroVencimento: DateTime(2027, 3, 12),
          partes: const [],
          cartaoId: cartao,
        ),
      );
      await repositorio.gerarRecorrencias(hoje);
      expect((await faturas()).map((f) => f.competencia), [
        '2027-03',
        '2027-04',
        '2027-05',
      ]);

      final compra = await banco.select(banco.compras).getSingle();
      await repositorio.anteciparParcelas(compra, hoje);
      await repositorio.gerarRecorrencias(hoje);

      // Tudo na fatura de agora; as faturas vazias dos meses seguintes saem.
      final geradas = await faturas();
      expect(geradas.map((f) => f.competencia), ['2027-03']);
      expect(geradas.single.valorCentavos, 30000);
      await expectLater(
        repositorio.anteciparParcelas(compra, hoje),
        throwsA(isA<AlteracaoNaoPermitida>()),
      );
    },
  );

  test(
    'antecipar vai para a fatura aberta quando a de agora já foi paga',
    () async {
      final cartao = await meuCartao();
      await repositorio.criarCompra(
        DadosCompra(
          descricao: 'Geladeira',
          valorTotal: 30000,
          quantidade: 3,
          dataCompra: DateTime(2027, 3, 2),
          primeiroVencimento: DateTime(2027, 3, 12),
          partes: const [],
          cartaoId: cartao,
        ),
      );
      await repositorio.gerarRecorrencias(hoje);
      final paga = (await faturas()).first;
      await repositorio.definirPagamento(paga.id, hoje);

      final compra = await banco.select(banco.compras).getSingle();
      await repositorio.anteciparParcelas(compra, hoje);
      await repositorio.gerarRecorrencias(hoje);

      // A fatura paga não muda; as duas parcelas que faltavam vão juntas
      // para a primeira fatura aberta.
      final geradas = await faturas();
      expect(geradas.map((f) => f.competencia), ['2027-03', '2027-04']);
      expect(geradas.map((f) => f.valorCentavos), [10000, 20000]);
    },
  );

  test('antecipar adianta a cobrança de quem ainda deve', () async {
    final cartao = await meuCartao();
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Geladeira',
        valorTotal: 30000,
        quantidade: 3,
        dataCompra: DateTime(2027, 3, 2),
        primeiroVencimento: DateTime(2027, 3, 12),
        partes: [Parte(pessoaId: ana, valor: 15000)],
        cartaoId: cartao,
      ),
    );
    final compra = await banco.select(banco.compras).getSingle();
    await repositorio.anteciparParcelas(compra, hoje);

    final cobrancas = await banco.select(banco.cobrancas).get();
    expect(cobrancas, hasLength(3));
    // As duas que iam vencer depois passam a vencer hoje; a primeira fica.
    final vencimentos = cobrancas.map((c) => c.vencimento).toList()..sort();
    expect(vencimentos, [hoje, hoje, DateTime(2027, 3, 12)]);
  });
  test('pagar e receber sem conta usam a conta principal', () async {
    final itau = await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú',
        saldoInicial: const Value(100000),
        principal: const Value(true),
      ),
    );
    await repositorio.salvarContaBancaria(
      ContasBancariasCompanion.insert(nome: 'Nubank'),
    );
    final minha = await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(20000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.eu,
      ),
    );
    final daFamilia = await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Internet da mãe',
        valorCentavos: const Value(10000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.familia,
      ),
    );
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 300000,
      data: DateTime(2027, 3, 5),
    );
    final entrada = await banco.select(banco.entradas).getSingle();

    await repositorio.definirPagamento(minha, hoje);
    await repositorio.definirPagamento(daFamilia, hoje);
    await repositorio.marcarEntradaRecebida(entrada.id, hoje);

    final boletos = {
      for (final b in await banco.select(banco.boletos).get()) b.id: b,
    };
    expect(boletos[minha]!.contaId, itau);
    // O dinheiro da família não sai de mim: não ganha conta.
    expect(boletos[daFamilia]!.contaId, isNull);
    expect((await banco.select(banco.entradas).getSingle()).contaId, itau);

    final saldo = saldoDaConta(
      conta: (await repositorio.observarContasBancarias().first).firstWhere(
        (c) => c.id == itau,
      ),
      entradas: await repositorio.observarEntradas().first,
      boletos: await repositorio.observarBoletos().first,
      parcelas: await repositorio.observarParcelas().first,
    );
    expect(saldo.saldo, 380000);
  });

  test(
    'com duas contas e nenhuma principal o pagamento fica sem conta',
    () async {
      await repositorio.salvarContaBancaria(
        ContasBancariasCompanion.insert(nome: 'Itaú'),
      );
      await repositorio.salvarContaBancaria(
        ContasBancariasCompanion.insert(nome: 'Nubank'),
      );
      final boleto = await repositorio.salvarBoleto(
        BoletosCompanion.insert(
          descricao: 'Luz',
          valorCentavos: const Value(20000),
          vencimento: DateTime(2027, 3, 20),
          quemArca: QuemArca.eu,
        ),
      );
      await repositorio.definirPagamento(boleto, hoje);
      // Chutar uma das duas seria pior que deixar em branco.
      expect((await banco.select(banco.boletos).getSingle()).contaId, isNull);
    },
  );

  test(
    'a conta escolhida no lançamento não é trocada pela principal',
    () async {
      await repositorio.salvarContaBancaria(
        ContasBancariasCompanion.insert(
          nome: 'Itaú',
          principal: const Value(true),
        ),
      );
      final nubank = await repositorio.salvarContaBancaria(
        ContasBancariasCompanion.insert(nome: 'Nubank'),
      );
      final boleto = await repositorio.salvarBoleto(
        BoletosCompanion.insert(
          descricao: 'Luz',
          valorCentavos: const Value(20000),
          vencimento: DateTime(2027, 3, 20),
          quemArca: QuemArca.eu,
          contaId: Value(nubank),
        ),
      );
      await repositorio.definirPagamento(boleto, hoje);
      expect((await banco.select(banco.boletos).getSingle()).contaId, nubank);
    },
  );
  test('desfazer a volta para pendente devolve a multa', () async {
    final id = await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(20000),
        vencimento: DateTime(2027, 3, 20),
        quemArca: QuemArca.eu,
      ),
    );
    await repositorio.definirPagamento(id, hoje, valorPago: const Value(21500));
    final pago = await banco.select(banco.boletos).getSingle();

    // Desmarcar limpa o valor pago...
    await repositorio.definirPagamento(id, null);
    expect((await banco.select(banco.boletos).getSingle()).valorPago, isNull);

    // ...e o Desfazer traz de volta o pagamento inteiro, com a multa.
    await repositorio.restaurarPagamento(pago);
    final depois = await banco.select(banco.boletos).getSingle();
    expect(depois.pagoEm, pago.pagoEm);
    expect(depois.valorPago, 21500);
    expect(financasDoMes(await dados(), mes).boletosPagos, 21500);

    // Restaurar um boleto que estava pendente deixa pendente.
    final pendente = (await banco.select(banco.boletos).getSingle());
    await repositorio.definirPagamento(id, null);
    await repositorio.restaurarPagamento(
      pendente.copyWith(
        pagoEm: const Value(null),
        valorPago: const Value(null),
      ),
    );
    final fim = await banco.select(banco.boletos).getSingle();
    expect(fim.pagoEm, isNull);
    expect(fim.valorPago, isNull);
  });
  test(
    'o limite do cartão ignora compra antiga que nunca teve fatura',
    () async {
      final cartao = await meuCartao();
      await repositorio.criarCompra(
        DadosCompra(
          descricao: 'Antiga',
          valorTotal: 10000,
          quantidade: 1,
          dataCompra: DateTime(2027, 1, 2),
          primeiroVencimento: DateTime(2027, 1, 12),
          partes: const [],
          cartaoId: cartao,
        ),
      );
      await repositorio.criarCompra(
        DadosCompra(
          descricao: 'De agora',
          valorTotal: 6000,
          quantidade: 1,
          dataCompra: DateTime(2027, 3, 2),
          primeiroVencimento: DateTime(2027, 3, 12),
          partes: const [],
          cartaoId: cartao,
        ),
      );
      await repositorio.gerarRecorrencias(hoje);

      final parcelas = await repositorio.observarParcelasDoCartao(cartao).first;
      final geradas = await faturas();
      // Só a fatura de agora existe: a de janeiro nunca foi criada.
      expect(geradas.map((f) => f.competencia), ['2027-03']);

      final limite = limiteDoCartao(
        limite: 50000,
        parcelas: parcelas,
        atual: '2027-03',
        competenciasPagas: {
          for (final f in geradas)
            if (f.pagoEm != null) f.competencia!,
        },
        competenciasEmAberto: {
          for (final f in geradas)
            if (f.pagoEm == null) f.competencia!,
        },
      );
      expect(limite.usado, 6000);
      expect(limite.disponivel, 44000);
    },
  );
}
