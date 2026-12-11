import 'package:avia/app/rotina.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/avisos.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Banco banco;
  late Repositorio repositorio;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repositorio = Repositorio(banco);
  });

  tearDown(() => banco.close());

  Future<int> luz({int dia = 20}) => repositorio.salvarBoleto(
    BoletosCompanion.insert(
      descricao: 'Luz',
      vencimento: DateTime(2027, 1, dia),
      linhaDigitavel: const Value('123'),
      quemArca: QuemArca.eu,
    ),
  );

  Future<List<BoletoDetalhado>> boletos() =>
      repositorio.observarBoletos().first;

  List<Aviso> planejar(
    List<BoletoDetalhado> itens,
    ConfigAvisos config,
    DateTime agora, {
    Map<String, DateTime> adiados = const {},
  }) => planejarAvisos(
    boletos: itens,
    cobrancas: const [],
    agora: agora,
    config: config,
    adiados: adiados,
  );

  List<int> horasDoDia(List<Aviso> avisos, int dia) => [
    for (final aviso in avisos)
      if (aviso.quando.day == dia) aviso.quando.hour,
  ];

  group('despertador', () {
    test('sem repetir, toca uma vez por dia como sempre', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(),
        DateTime(2027, 1, 20, 6),
      );
      expect(horasDoDia(avisos, 20), [9]);
    });

    test('repete de 3 em 3 horas até as 21h no dia do vencimento', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(repetirACadaHoras: 3),
        DateTime(2027, 1, 20, 6),
      );
      expect(horasDoDia(avisos, 20), [9, 12, 15, 18, 21]);
      expect(avisos.map((a) => a.id).toSet(), hasLength(avisos.length));
    });

    test('depois de vencida a conta continua repetindo', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(repetirACadaHoras: 4),
        DateTime(2027, 1, 22, 6),
      );
      expect(horasDoDia(avisos, 22), [9, 13, 17, 21]);
      expect(
        avisos.firstWhere((a) => a.quando.hour == 13).corpo,
        'Vixe, venceu: Luz.',
      );
    });

    test('hora que passou não toca de novo', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(repetirACadaHoras: 3),
        DateTime(2027, 1, 20, 13),
      );
      expect(horasDoDia(avisos, 20), [15, 18, 21]);
    });

    test('conta que ainda não venceu não repete no dia', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(repetirACadaHoras: 3),
        DateTime(2027, 1, 10, 6),
      );
      // Dia 18 é "vence em 2 dias": um aviso só. Repetir é para o que vence
      // hoje ou está vencido.
      expect(horasDoDia(avisos, 18), [9]);
      expect(horasDoDia(avisos, 20), [9]);
    });

    test('repete só nos primeiros dias, para não lotar os alarmes', () async {
      await luz(dia: 5);
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(repetirACadaHoras: 3),
        DateTime(2027, 1, 20, 6),
      );
      final porDia = {
        for (final dia in [20, 21, 22, 23, 24])
          dia: horasDoDia(avisos, dia).length,
      };
      expect(porDia, {20: 5, 21: 5, 22: 5, 23: 1, 24: 1});
    });

    test('pago não repete mais', () async {
      final id = await luz();
      await repositorio.definirPagamento(id, DateTime(2027, 1, 20));
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(repetirACadaHoras: 3),
        DateTime(2027, 1, 20, 6),
      );
      expect(avisos, isEmpty);
    });

    test('hora do aviso depois do limite não repete', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(hora: 21, repetirACadaHoras: 1),
        DateTime(2027, 1, 20, 6),
      );
      expect(horasDoDia(avisos, 20), [21]);
    });
  });

  group('insistir', () {
    test('dias escolhidos avisam só neles, como sempre', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(diasEscolhidos: [7, 2]),
        DateTime(2027, 1, 2),
      );
      expect(avisos.take(3).map((a) => a.quando.day), [13, 18, 20]);
    });

    test('insistindo, avisa todo dia desde o primeiro dia escolhido', () async {
      await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(diasEscolhidos: [7, 2], insistir: true),
        DateTime(2027, 1, 2),
      );
      expect(avisos.take(9).map((a) => a.quando.day), [
        13, 14, 15, 16, 17, 18, 19, 20, 21, //
      ]);
      expect(
        avisos.firstWhere((a) => a.quando.day == 14).corpo,
        'Avia! Luz vence em 6 dias.',
      );
    });
  });

  group('adiar', () {
    test('o aviso adiado toca na hora escolhida', () async {
      final id = await luz();
      final quando = DateTime(2027, 1, 20, 14, 30);
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(),
        DateTime(2027, 1, 20, 10),
        adiados: {'boleto:$id': quando},
      );
      final adiado = avisos.singleWhere((a) => a.quando == quando);
      expect(adiado.id, idDoAdiamento('boleto:$id'));
      expect(adiado.corpo, contains('Luz'));
      expect(adiado.acao, 'boleto:$id');
      // Continua em ordem de horário.
      final horarios = avisos.map((a) => a.quando).toList();
      expect(horarios, [...horarios]..sort());
    });

    test('adiamento de conta paga some', () async {
      final id = await luz();
      await repositorio.definirPagamento(id, DateTime(2027, 1, 20));
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(),
        DateTime(2027, 1, 20, 10),
        adiados: {'boleto:$id': DateTime(2027, 1, 20, 14)},
      );
      expect(avisos, isEmpty);
    });

    test('adiamento que já passou não toca', () async {
      final id = await luz();
      final avisos = planejar(
        await boletos(),
        const ConfigAvisos(),
        DateTime(2027, 1, 20, 16),
        adiados: {'boleto:$id': DateTime(2027, 1, 20, 14)},
      );
      expect(avisos.where((a) => a.titulo.contains('adiado')), isEmpty);
    });

    test('o id do adiamento é estável e separa os itens', () {
      expect(idDoAdiamento('boleto:12'), idDoAdiamento('boleto:12'));
      expect(idDoAdiamento('boleto:12'), isNot(idDoAdiamento('boleto:13')));
      expect(idDoAdiamento('boleto:12'), greaterThanOrEqualTo(2000));
    });
  });
  group('opções de adiar', () {
    final config = const ConfigAvisos();

    test('de manhã oferece 1h, 3h, hoje à noite e amanhã', () {
      final opcoes = opcoesDeAdiamento(DateTime(2027, 1, 20, 9), config);
      expect(opcoes.map((o) => o.$1), [
        'Daqui a 1 hora',
        'Daqui a 3 horas',
        'Hoje às 20:00',
        'Amanhã às 09:00',
      ]);
      expect(opcoes.first.$2, DateTime(2027, 1, 20, 10));
      expect(opcoes.last.$2, DateTime(2027, 1, 21, 9));
    });

    test('à noite não oferece hoje à noite', () {
      final opcoes = opcoesDeAdiamento(DateTime(2027, 1, 20, 19), config);
      expect(opcoes.map((o) => o.$1), isNot(contains('Hoje às 20:00')));
    });

    test('amanhã usa a hora do aviso escolhida nos ajustes', () {
      final opcoes = opcoesDeAdiamento(
        DateTime(2027, 1, 20, 9),
        const ConfigAvisos(hora: 7, minuto: 30),
      );
      expect(opcoes.last, ('Amanhã às 07:30', DateTime(2027, 1, 21, 7, 30)));
    });

    test('vira o mês corretamente', () {
      final opcoes = opcoesDeAdiamento(DateTime(2027, 1, 31, 23), config);
      expect(opcoes.last.$2, DateTime(2027, 2, 1, 9));
    });
  });

  group('guardado no aparelho', () {
    test('as opções de repetição sobrevivem a fechar o app', () async {
      SharedPreferences.setMockInitialValues({});
      final primeiro = ProviderContainer();
      addTearDown(primeiro.dispose);
      await primeiro.read(configAvisosProvider.future);
      await primeiro
          .read(configAvisosProvider.notifier)
          .salvar(
            const ConfigAvisos(
              repetirACadaHoras: 2,
              insistir: true,
              diasEscolhidos: [7],
            ),
          );

      final segundo = ProviderContainer();
      addTearDown(segundo.dispose);
      final lida = await segundo.read(configAvisosProvider.future);
      expect(lida.repetirACadaHoras, 2);
      expect(lida.insistir, isTrue);
      expect(lida.diasEscolhidos, [7]);
    });

    test('adiar de novo troca a hora e o que passou sai da lista', () async {
      SharedPreferences.setMockInitialValues({});
      final agora = DateTime(2027, 1, 20, 10);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final adiados = container.read(avisosAdiadosProvider.notifier);
      await container.read(avisosAdiadosProvider.future);

      await adiados.adiar('boleto:1', DateTime(2027, 1, 20, 11), agora);
      await adiados.adiar('boleto:2', DateTime(2027, 1, 20, 12), agora);
      await adiados.adiar('boleto:1', DateTime(2027, 1, 20, 15), agora);
      expect(container.read(avisosAdiadosProvider).value, {
        'boleto:2': DateTime(2027, 1, 20, 12),
        'boleto:1': DateTime(2027, 1, 20, 15),
      });

      // Mais tarde, quando o primeiro já tocou, ele não fica para sempre.
      await adiados.adiar(
        'boleto:3',
        DateTime(2027, 1, 20, 20),
        DateTime(2027, 1, 20, 13),
      );
      expect(
        container.read(avisosAdiadosProvider).value!.keys,
        unorderedEquals(['boleto:1', 'boleto:3']),
      );

      final outro = ProviderContainer();
      addTearDown(outro.dispose);
      expect(
        (await outro.read(avisosAdiadosProvider.future)).keys,
        unorderedEquals(['boleto:1', 'boleto:3']),
      );
    });
  });
}
