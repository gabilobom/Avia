import 'package:avia/dados/banco.dart';
import 'package:avia/servicos/sincronizacao.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class ArmazemFalso implements ArmazemRemoto {
  final documentos = <String, Map<String, Map<String, Object?>>>{};
  var gravacoes = 0;
  var falhar = false;

  @override
  Future<void> gravar(List<OperacaoRemota> operacoes) async {
    if (falhar) throw Exception('sem rede');
    for (final operacao in operacoes) {
      gravacoes++;
      final tabela = documentos.putIfAbsent(operacao.tabela, () => {});
      final dados = operacao.dados;
      if (dados == null) {
        tabela.remove('${operacao.id}');
      } else {
        tabela['${operacao.id}'] = Map.of(dados);
      }
    }
  }

  @override
  Future<Map<String, List<Map<String, Object?>>>> baixarTudo() async => {
    for (final entrada in documentos.entries)
      entrada.key: entrada.value.values.toList(),
  };
}

void main() {
  late Banco banco;
  late ArmazemFalso remoto;
  late Sincronizador sincronizador;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    remoto = ArmazemFalso();
    sincronizador = Sincronizador(banco, remoto);
  });

  tearDown(() => banco.close());

  Future<int> boleto(String nome) => banco
      .into(banco.boletos)
      .insert(
        BoletosCompanion.insert(
          descricao: nome,
          vencimento: DateTime(2027, 1, 10),
          quemArca: QuemArca.eu,
        ),
      );

  test('envia inclusões, alterações e exclusões uma vez só', () async {
    final luz = await boleto('Luz');
    final agua = await boleto('Água');
    await (banco.update(banco.boletos)..where((b) => b.id.equals(luz))).write(
      const BoletosCompanion(valorCentavos: Value(9000)),
    );

    expect(await sincronizador.enviar(limite: 100), 2);
    expect(remoto.documentos['boletos']!['$luz']!['valor_centavos'], 9000);
    expect(await sincronizador.pendentes(), 0);

    await (banco.delete(banco.boletos)..where((b) => b.id.equals(agua))).go();
    expect(await sincronizador.enviar(limite: 100), 1);
    expect(remoto.documentos['boletos']!.keys, ['$luz']);
  });

  test('respeita o limite do dia e guarda o resto para depois', () async {
    for (var i = 0; i < 5; i++) {
      await boleto('Conta $i');
    }
    expect(await sincronizador.enviar(limite: 2), 2);
    expect(await sincronizador.pendentes(), 3);
    expect(await sincronizador.enviar(limite: 100), 3);
    expect(await sincronizador.pendentes(), 0);
  });

  test('falha de rede não perde a fila', () async {
    await boleto('Luz');
    remoto.falhar = true;
    await expectLater(sincronizador.enviar(limite: 100), throwsException);
    expect(await sincronizador.pendentes(), 1);
    remoto.falhar = false;
    expect(await sincronizador.enviar(limite: 100), 1);
  });

  test('aparelho novo recupera tudo da nuvem', () async {
    await boleto('Luz');
    await banco
        .into(banco.categorias)
        .insert(CategoriasCompanion.insert(nome: 'Casa'));
    await sincronizador.enfileirarTudo();
    await sincronizador.enviar(limite: 1000);

    final novo = Banco(NativeDatabase.memory());
    final outro = Sincronizador(novo, remoto);
    expect(await outro.aparelhoVazio(), isTrue);
    expect(await outro.restaurar(), 3);
    expect((await novo.select(novo.boletos).getSingle()).descricao, 'Luz');
    expect((await novo.select(novo.pessoas).getSingle()).ehEu, isTrue);
    expect(await outro.pendentes(), 0);
    expect(await outro.aparelhoVazio(), isFalse);
    expect(await outro.tamanhoEstimado(), greaterThan(0));
    await novo.close();
  });
}
