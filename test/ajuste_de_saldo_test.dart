import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/contas.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<SaldoDaConta> saldo() async => saldoDaConta(
    conta: (await repositorio.observarContasBancarias().first).single,
    entradas: await repositorio.observarEntradas().first,
    boletos: await repositorio.observarBoletos().first,
    parcelas: await repositorio.observarParcelas().first,
  );

  test(
    'ajustar o saldo acerta o ponto de partida e mantém o movimento',
    () async {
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
      final boleto = await repositorio.salvarBoleto(
        BoletosCompanion.insert(
          descricao: 'Luz',
          valorCentavos: const Value(20000),
          vencimento: DateTime(2027, 3, 20),
          quemArca: QuemArca.eu,
          contaId: Value(contaId),
        ),
      );
      await repositorio.definirPagamento(boleto, DateTime(2027, 3, 20));

      final antes = await saldo();
      expect(antes.saldo, 380000);

      // O banco mostra 375.000: faltou lançar 5.000 de alguma coisa antiga.
      final inicial = saldoInicialParaAjuste(antes, 375000);
      expect(inicial, 95000);
      await repositorio.salvarContaBancaria(
        ContasBancariasCompanion(saldoInicial: Value(inicial)),
        id: contaId,
      );

      final depois = await saldo();
      expect(depois.inicial, 95000);
      expect(depois.saldo, 375000);
      expect(depois.movimento, antes.movimento);
    },
  );
}
