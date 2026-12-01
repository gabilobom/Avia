import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/servicos/sincronizacao.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

typedef Documento = ({
  Map<String, Object?>? dados,
  DateTime em,
  String aparelho,
});

class NuvemFalsa {
  final documentos = <String, Map<int, Documento>>{};
  var relogio = DateTime(2027);
}

class ArmazemFalso implements ArmazemRemoto {
  ArmazemFalso(this.nuvem, this.aparelho);

  final NuvemFalsa nuvem;
  var falhar = false;

  @override
  final String aparelho;

  @override
  Future<void> gravar(List<OperacaoRemota> operacoes) async {
    if (falhar) throw Exception('sem rede');
    for (final operacao in operacoes) {
      nuvem.relogio = nuvem.relogio.add(const Duration(seconds: 1));
      nuvem.documentos.putIfAbsent(operacao.tabela, () => {})[operacao.id] = (
        dados: operacao.dados == null ? null : Map.of(operacao.dados!),
        em: nuvem.relogio,
        aparelho: aparelho,
      );
    }
  }

  List<MudancaRemota> desde(String tabela, DateTime data) => [
    for (final doc in (nuvem.documentos[tabela] ?? const {}).entries)
      if (doc.value.em.isAfter(data))
        MudancaRemota(
          id: doc.key,
          dados: doc.value.dados,
          em: doc.value.em,
          aparelho: doc.value.aparelho,
        ),
  ];

  @override
  Stream<List<MudancaRemota>> mudancas(String tabela, DateTime data) =>
      Stream.value(desde(tabela, data));
}

class Aparelho {
  Aparelho(NuvemFalsa nuvem, String nome)
    : banco = Banco(NativeDatabase.memory()),
      armazem = ArmazemFalso(nuvem, nome) {
    sincronizador = Sincronizador(banco, armazem);
    repositorio = Repositorio(banco);
  }

  final Banco banco;
  final ArmazemFalso armazem;
  late final Sincronizador sincronizador;
  late final Repositorio repositorio;

  Future<void> enviar() => sincronizador.enviar(limite: 1000);

  Future<void> receber() async {
    for (final tabela in tabelasSincronizadas) {
      await sincronizador.aplicar(tabela, armazem.desde(tabela, DateTime(0)));
    }
  }

  Future<List<Boleto>> boletos() => banco.select(banco.boletos).get();
}

void main() {
  late NuvemFalsa nuvem;
  late Aparelho celular;
  late Aparelho computador;

  setUp(() {
    nuvem = NuvemFalsa();
    celular = Aparelho(nuvem, 'celular');
    computador = Aparelho(nuvem, 'computador');
  });

  tearDown(() async {
    await celular.banco.close();
    await computador.banco.close();
  });

  Future<int> boleto(Aparelho aparelho, String nome) =>
      aparelho.repositorio.salvarBoleto(
        BoletosCompanion(
          descricao: Value(nome),
          vencimento: Value(DateTime(2027, 1, 10)),
          quemArca: const Value(QuemArca.eu),
        ),
      );

  test('ids novos são grandes e diferentes entre aparelhos', () async {
    final a = await boleto(celular, 'Luz');
    final b = await boleto(computador, 'Luz');
    expect(a, isNot(b));
    expect(a, greaterThan(1 << 40));
    expect(a, lessThan(9007199254740992));
  });

  test(
    'o que um aparelho cria aparece no outro, e as edições voltam',
    () async {
      final luz = await boleto(celular, 'Luz');
      await celular.enviar();
      await computador.receber();

      expect((await computador.boletos()).single.descricao, 'Luz');
      expect(await computador.sincronizador.pendentes(), 0);

      await (computador.banco.update(computador.banco.boletos)
            ..where((b) => b.id.equals(luz)))
          .write(const BoletosCompanion(valorCentavos: Value(9000)));
      await computador.enviar();
      await celular.receber();
      expect((await celular.boletos()).single.valorCentavos, 9000);
    },
  );

  test('exclusão chega aos outros aparelhos', () async {
    final luz = await boleto(celular, 'Luz');
    await celular.enviar();
    await computador.receber();

    await computador.repositorio.excluirBoleto(luz);
    await computador.enviar();
    expect(nuvem.documentos['boletos']![luz]!.dados, isNull);

    await celular.receber();
    expect(await celular.boletos(), isEmpty);
  });

  test('alteração local ainda não enviada não é sobrescrita', () async {
    final luz = await boleto(celular, 'Luz');
    await celular.enviar();
    await computador.receber();
    await (computador.banco.update(computador.banco.boletos)
          ..where((b) => b.id.equals(luz)))
        .write(const BoletosCompanion(valorCentavos: Value(100)));
    await computador.enviar();

    await (celular.banco.update(celular.banco.boletos)
          ..where((b) => b.id.equals(luz)))
        .write(const BoletosCompanion(valorCentavos: Value(200)));
    await celular.receber();
    expect((await celular.boletos()).single.valorCentavos, 200);
  });

  test('mesma conta gerada nos dois aparelhos fica uma só', () async {
    for (final aparelho in [celular, computador]) {
      await aparelho.banco
          .into(aparelho.banco.recorrencias)
          .insert(
            RecorrenciasCompanion.insert(
              id: const Value(5),
              nome: 'Aluguel',
              diaVencimento: 5,
              quemArca: QuemArca.eu,
              ultimaCompetencia: '2027-01',
            ),
          );
    }
    final ids = <int>[];
    for (final aparelho in [celular, computador]) {
      ids.add(
        await aparelho.banco
            .into(aparelho.banco.boletos)
            .insert(
              BoletosCompanion.insert(
                id: Value(aparelho == celular ? 1000 : 2000),
                descricao: 'Aluguel',
                vencimento: DateTime(2027, 2, 5),
                quemArca: QuemArca.eu,
                recorrenciaId: const Value(5),
                competencia: const Value('2027-02'),
              ),
            ),
      );
    }
    for (var rodada = 0; rodada < 3; rodada++) {
      await celular.enviar();
      await computador.enviar();
      await celular.receber();
      await computador.receber();
    }
    List<int> aluguel(List<Boleto> lista) => [
      for (final b in lista)
        if (b.descricao == 'Aluguel') b.id,
    ];
    expect(aluguel(await celular.boletos()), [1000]);
    expect(aluguel(await computador.boletos()), [1000]);
  });

  test('filho que chega antes do pai é aceito', () async {
    await computador.sincronizador.aplicar('cobrancas', [
      MudancaRemota(
        id: 77,
        dados: const {
          'parcela_id': 55,
          'pessoa_id': 1,
          'valor': 1000,
          'vencimento': '2027-01-10',
        },
        em: DateTime(2027),
        aparelho: 'celular',
      ),
    ]);
    expect(
      await computador.banco.select(computador.banco.cobrancas).get(),
      hasLength(1),
    );
  });

  test('falha de rede não perde a fila', () async {
    await boleto(celular, 'Luz');
    celular.armazem.falhar = true;
    await expectLater(celular.enviar(), throwsException);
    expect(await celular.sincronizador.pendentes(), 1);
    celular.armazem.falhar = false;
    await celular.enviar();
    expect(await celular.sincronizador.pendentes(), 0);
  });
}
