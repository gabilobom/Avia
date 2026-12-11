import 'package:avia/app/financas.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/financeiro.dart';
import 'package:avia/telas/comum/valores.dart';
import 'package:avia/telas/financas/graficos.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;
  final mes = DateTime(2027, 3);

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  // Uma categoria com limite de R$ 800 e um boleto meu nela.
  Future<DadosFinanceiros> comGasto(int gasto) async {
    final categoria = await repositorio.salvarCategoria(
      nome: 'Mercado',
      limite: 80000,
    );
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Compras do mês',
        valorCentavos: Value(gasto),
        vencimento: DateTime(2027, 3, 15),
        quemArca: QuemArca.eu,
        categoriaId: Value(categoria),
      ),
    );
    return DadosFinanceiros(
      boletos: await repositorio.observarBoletos().first,
      cobrancas: await repositorio.observarCobrancas().first,
      parcelas: await repositorio.observarParcelas().first,
      recebimentos: await repositorio.observarRecebimentos().first,
      entradas: await repositorio.observarEntradas().first,
      categorias: await repositorio.observarCategorias().first,
    );
  }

  test('passou do limite entra como estourada', () async {
    final usos = orcamentosEstourados(await comGasto(95000), mes);
    expect(usos, hasLength(1));
    expect(usos.single.estourou, isTrue);
    expect(usos.single.excedente, 15000);
    expect(
      DestaqueDoOrcamento.texto(usos.single),
      'Mercado: ${mostrarCentavos(95000)} de ${mostrarCentavos(80000)} '
      '(passou ${mostrarCentavos(15000)})',
    );
  });

  test('longe do limite não entra', () async {
    expect(orcamentosEstourados(await comGasto(50000), mes), isEmpty);
  });

  test('perto do limite entra sem ter estourado', () async {
    final usos = orcamentosEstourados(await comGasto(70000), mes);
    expect(usos, hasLength(1));
    expect(usos.single.estourou, isFalse);
    expect(usos.single.excedente, 0);
    expect(DestaqueDoOrcamento.texto(usos.single), 'Mercado: 87% do limite');
  });
}
