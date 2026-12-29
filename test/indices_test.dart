import 'package:avia/app/indices.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dominio/indices.dart';
import 'package:avia/servicos/indices.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Fonte implements FonteDeIndices {
  final pedidos = <(SerieDoBc, DateTime)>[];
  bool semInternet = false;
  Map<DateTime, double> taxas = {DateTime(2026, 12, 14): 0.05};

  @override
  Future<Map<DateTime, double>> buscar(
    SerieDoBc serie,
    DateTime de,
    DateTime ate,
  ) async {
    pedidos.add((serie, de));
    if (semInternet) throw http.ClientException('sem internet');
    return taxas;
  }
}

class _Dia extends Hoje {
  _Dia(this.dia);
  final DateTime dia;
  @override
  DateTime build() => dia;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Investimento investimento({Indexador indexador = Indexador.cdi}) =>
      Investimento(
        id: 1,
        nome: 'CDB',
        tipo: TipoDeInvestimento.cdb,
        indexador: indexador,
        taxa: 11000,
        aplicadoEm: DateTime(2026, 6, 17),
        liquidezDiaria: false,
      );

  Future<Indices> abrir(
    _Fonte fonte,
    DateTime dia, {
    Indexador indexador = Indexador.cdi,
  }) async {
    final container = ProviderContainer(
      overrides: [
        hojeProvider.overrideWith(() => _Dia(dia)),
        fonteDeIndicesProvider.overrideWithValue(fonte),
        investimentosProvider.overrideWithValue(
          AsyncData([investimento(indexador: indexador)]),
        ),
        movimentosDeInvestimentoProvider.overrideWithValue(const AsyncData([])),
      ],
    );
    addTearDown(container.dispose);
    container.listen(indicesProvider, (_, _) {});
    await container.read(indicesProvider.future);
    // Primeiro vem o que está no aparelho; o que foi baixado chega depois.
    await pumpEventQueue();
    return container.read(indicesProvider).requireValue;
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('busca uma vez por dia, só o que falta, e guarda', () async {
    final fonte = _Fonte();
    final dia = DateTime(2026, 12, 15);
    expect((await abrir(fonte, dia))[SerieDoBc.cdi]!.taxas, hasLength(1));
    // Pede desde 1º de janeiro, não a data da aplicação.
    expect(fonte.pedidos.single, (SerieDoBc.cdi, DateTime(2026)));

    await abrir(fonte, dia);
    expect(fonte.pedidos, hasLength(1));

    fonte.taxas = {DateTime(2026, 12, 15): 0.05};
    final depois = await abrir(fonte, DateTime(2026, 12, 16));
    expect(fonte.pedidos.last, (SerieDoBc.cdi, DateTime(2026, 12, 14)));
    expect(depois[SerieDoBc.cdi]!.taxas, hasLength(2));
  });

  test('taxa do último dia útil ainda não saiu: consulta de novo', () async {
    expect(
      taxasEmDia(SerieDoBc.cdi, DateTime(2026, 12, 11), DateTime(2026, 12, 14)),
      isTrue,
    );
    final fonte = _Fonte();
    final dia = DateTime(2026, 12, 16);
    await abrir(fonte, dia);
    fonte.taxas = {DateTime(2026, 12, 15): 0.05};
    final indices = await abrir(fonte, dia);
    expect(fonte.pedidos, hasLength(2));
    expect(indices[SerieDoBc.cdi]!.ultimoDia, DateTime(2026, 12, 15));
    // Já em dia, não pergunta mais hoje.
    await abrir(fonte, dia);
    expect(fonte.pedidos, hasLength(2));
  });

  test('sem internet usa o que já baixou', () async {
    final fonte = _Fonte();
    await abrir(fonte, DateTime(2026, 12, 15));
    fonte.semInternet = true;
    final indices = await abrir(fonte, DateTime(2026, 12, 16));
    expect(indices[SerieDoBc.cdi]!.ultimoDia, DateTime(2026, 12, 14));
  });

  test('prefixado não consulta nada', () async {
    final fonte = _Fonte();
    await abrir(fonte, DateTime(2026, 12, 15), indexador: Indexador.prefixado);
    expect(fonte.pedidos, isEmpty);
  });

  test('lê a resposta do Banco Central e divide períodos longos', () async {
    final urls = <Uri>[];
    final banco = BancoCentral(
      cliente: MockClient((pedido) async {
        urls.add(pedido.url);
        return urls.length == 1
            ? http.Response('[{"data":"02/01/2015","valor":"0.043"}]', 200)
            : http.Response('{"erro":{"detail":"Value(s) not found"}}', 404);
      }),
    );
    final taxas = await banco.buscar(
      SerieDoBc.cdi,
      DateTime(2015),
      DateTime(2026, 12, 16),
    );
    expect(taxas, {DateTime(2015, 1, 2): 0.043});
    expect(urls, hasLength(2));
    expect(urls.first.path, contains('bcdata.sgs.12'));
    expect(urls.first.queryParameters['dataInicial'], '01/01/2015');
  });

  test('erro do servidor não passa por período vazio', () async {
    final banco = BancoCentral(
      cliente: MockClient((_) async => http.Response('fora do ar', 503)),
    );
    await expectLater(
      banco.buscar(SerieDoBc.cdi, DateTime(2026), DateTime(2026, 2)),
      throwsA(isA<http.ClientException>()),
    );
  });
}
