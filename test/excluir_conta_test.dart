import 'package:avia/app/exclusao.dart';
import 'package:avia/app/extras.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/app/rotina.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/servicos/autenticacao.dart';
import 'package:avia/servicos/banco_da_conta.dart';
import 'package:avia/servicos/convites.dart';
import 'package:avia/servicos/exclusao.dart';
import 'package:avia/telas/ajustes/tela_excluir_conta.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' hide main;

class _DadosFalsos implements DadosDaConta {
  final apagados = <String>[];
  var falhar = false;

  @override
  Future<void> apagar(String usuarioId) async {
    if (falhar) throw Exception('sem internet');
    apagados.add(usuarioId);
  }
}

void main() {
  late Banco banco;
  late ContaFalsa conta;
  late _DadosFalsos dados;
  late ConvitesFalsos convites;
  late ArquivosFalsos arquivos;
  late ProviderContainer c;

  Future<void> preparar({Acesso acesso = Acesso.convidado}) async {
    SharedPreferences.setMockInitialValues({
      'dono_do_banco_principal': 'u1',
      'nuvem_ativa': false,
      'nuvem_enviou_tudo_avia': true,
      'foto_do_perfil_u1': 'AAAA',
      'tema_cor': 7,
    });
    banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    conta = ContaFalsa(const Usuario(id: 'u1', email: 'ana@exemplo.com'));
    dados = _DadosFalsos();
    convites = ConvitesFalsos(acesso: acesso)
      ..convidadosAtuais.add('ana@exemplo.com');
    arquivos = ArquivosFalsos();
    c = ProviderContainer(
      overrides: [
        autenticacaoProvider.overrideWithValue(conta),
        convitesProvider.overrideWithValue(convites),
        dadosDaContaProvider.overrideWithValue(dados),
        arquivosProvider.overrideWithValue(arquivos),
        avisosProvider.overrideWithValue(AvisosFalsos()),
        widgetDaTelaProvider.overrideWithValue(WidgetFalso()),
        bancoProvider.overrideWithValue(banco),
      ],
    );
    addTearDown(c.dispose);
    c.listen(sessaoProvider, (_, _) {});
    await c.read(sessaoProvider.future);
    await c.read(acessoProvider.future);
    await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Bia'));
  }

  Future<List<String>> pessoas() async => [
    for (final p in await banco.select(banco.pessoas).get()) p.nome,
  ];

  test('apaga nuvem, aparelho, convite e login', () async {
    await preparar();
    expect(await c.read(exclusaoDeContaProvider).excluir(), isTrue);

    expect(dados.apagados, ['u1']);
    expect(await pessoas(), ['Eu']);
    expect(await banco.select(banco.filaDeEnvio).get(), isEmpty);
    expect(convites.convidadosAtuais, isNot(contains('ana@exemplo.com')));
    expect(arquivos.copiasApagadas, isTrue);
    expect(conta.excluida, isTrue);

    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getKeys().where((k) => k.contains('u1')), isEmpty);
    expect(preferencias.getInt('tema_cor'), 7);
    // Outra conta deste aparelho continua abrindo o banco dela.
    expect(await nomeDoBancoDaConta('u2'), 'avia_u2');
  });

  test('desistir na confirmação não apaga nada', () async {
    await preparar();
    conta.falhaAoConfirmar = const EntradaCancelada();
    await expectLater(
      c.read(exclusaoDeContaProvider).excluir(),
      throwsA(isA<EntradaCancelada>()),
    );
    expect(dados.apagados, isEmpty);
    expect(await pessoas(), ['Eu', 'Bia']);
    expect(conta.excluida, isFalse);
  });

  test('falha na nuvem mantém aparelho e login, e reenvia depois', () async {
    await preparar();
    dados.falhar = true;
    await expectLater(
      c.read(exclusaoDeContaProvider).excluir(),
      throwsException,
    );
    expect(await pessoas(), ['Eu', 'Bia']);
    expect(conta.excluida, isFalse);
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getBool('nuvem_enviou_tudo_avia'), isNull);

    dados.falhar = false;
    expect(await c.read(exclusaoDeContaProvider).excluir(), isTrue);
    expect(conta.excluida, isTrue);
  });

  test('o convite de quem cuida do app continua', () async {
    await preparar(acesso: Acesso.dono);
    expect(await c.read(exclusaoDeContaProvider).excluir(), isFalse);
    expect(convites.convidadosAtuais, contains('ana@exemplo.com'));
    expect(conta.excluida, isTrue);
  });

  testWidgets('a tela pede confirmação antes de excluir', (tester) async {
    await tester.runAsync(preparar);
    tester.view.physicalSize = const Size(412, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: TelaExcluirConta()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir minha conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(conta.excluida, isFalse);

    await tester.tap(find.text('Excluir minha conta'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Excluir tudo'));
      for (var i = 0; i < 20; i++) {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    expect(conta.excluida, isTrue);
    expect(find.text('Conta excluída.'), findsOneWidget);
  });
}
