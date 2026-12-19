import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:avia/app/perfil.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/servicos/autenticacao.dart';
import 'package:avia/servicos/foto_do_perfil.dart';
import 'package:avia/telas/comum/foto_do_perfil.dart';
import 'package:avia/telas/comum/menu_da_conta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' hide main;

final _foto = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

class _NuvemFalsa implements FotoNaNuvem {
  final remotas = StreamController<Uint8List?>.broadcast();
  final gravadas = <(String, Uint8List?)>[];
  var falhar = false;

  @override
  Stream<Uint8List?> observar(String usuarioId) => remotas.stream;

  @override
  Future<void> gravar(String usuarioId, Uint8List? foto) async {
    if (falhar) throw Exception('sem internet');
    gravadas.add((usuarioId, foto));
  }
}

Future<void> _esperar() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _NuvemFalsa nuvem;

  setUp(() => nuvem = _NuvemFalsa());

  Future<ProviderContainer> abrir({String usuario = 'u1'}) async {
    final container = ProviderContainer(
      overrides: [
        autenticacaoProvider.overrideWithValue(
          ContaFalsa(Usuario(id: usuario, email: '$usuario@exemplo.com')),
        ),
        fotoNaNuvemProvider.overrideWithValue(nuvem),
      ],
    );
    addTearDown(container.dispose);
    container.listen(fotoDoPerfilProvider, (_, _) {});
    await container.read(sessaoProvider.future);
    await _esperar();
    return container;
  }

  Uint8List? fotoDe(ProviderContainer c) => c.read(fotoDoPerfilProvider).value;

  test('guarda no aparelho, envia e não mistura as contas', () async {
    SharedPreferences.setMockInitialValues({});
    final c = await abrir();
    await c.read(fotoDoPerfilProvider.notifier).definir(_foto);
    await _esperar();
    expect(nuvem.gravadas.single.$1, 'u1');
    expect(nuvem.gravadas.single.$2, _foto);

    expect(fotoDe(await abrir()), _foto);
    expect(fotoDe(await abrir(usuario: 'u2')), isNull);
  });

  test('recebe a foto trocada e removida em outro aparelho', () async {
    SharedPreferences.setMockInitialValues({});
    final c = await abrir();
    nuvem.remotas.add(_foto);
    await _esperar();
    expect(fotoDe(c), _foto);
    expect(nuvem.gravadas, isEmpty);
    nuvem.remotas.add(null);
    await _esperar();
    expect(fotoDe(c), isNull);
  });

  test('sem internet, a troca vence a nuvem e vai na próxima vez', () async {
    SharedPreferences.setMockInitialValues({});
    nuvem.falhar = true;
    final c = await abrir();
    await c.read(fotoDoPerfilProvider.notifier).definir(_foto);
    await _esperar();
    nuvem.remotas.add(Uint8List.fromList([1]));
    await _esperar();
    expect(fotoDe(c), _foto);

    nuvem.falhar = false;
    await abrir();
    expect(nuvem.gravadas.single.$1, 'u1');
    expect(nuvem.gravadas.single.$2, _foto);
  });

  test('nuvem desligada não envia; foto enorme é recusada', () async {
    SharedPreferences.setMockInitialValues({'nuvem_ativa': false});
    final c = await abrir();
    final perfil = c.read(fotoDoPerfilProvider.notifier);
    await perfil.definir(_foto);
    await _esperar();
    expect(nuvem.gravadas, isEmpty);
    await expectLater(
      perfil.definir(Uint8List(tamanhoMaximoDaFoto + 1)),
      throwsA(isA<FotoInvalida>()),
    );
    expect(fotoDe(c), _foto);
  });

  testWidgets('escolhe e remove a foto pelo menu da conta', (tester) async {
    SharedPreferences.setMockInitialValues({'nuvem_ativa': false});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          autenticacaoProvider.overrideWithValue(
            ContaFalsa(
              const Usuario(id: 'u1', nome: 'Ana', email: 'ana@exemplo.com'),
            ),
          ),
          fotoNaNuvemProvider.overrideWithValue(nuvem),
          escolhedorDeFotoProvider.overrideWithValue(
            ({required camera}) async => _foto,
          ),
        ],
        child: MaterialApp(
          home: Scaffold(appBar: AppBar(actions: const [MenuDaConta()])),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Conta'));
    await tester.pumpAndSettle();

    // A inicial precisa aparecer sobre o círculo.
    final cores = Theme.of(tester.element(find.text('A'))).colorScheme;
    expect(
      tester.widget<Text>(find.text('A')).style?.color,
      cores.onPrimaryContainer,
    );

    CircleAvatar circulo() => tester.widget(
      find
          .descendant(
            of: find.byType(FotoEditavel),
            matching: find.byType(CircleAvatar),
          )
          .first,
    );
    await tester.tap(find.byTooltip('Trocar foto'));
    await tester.pumpAndSettle();
    expect(find.text('Remover foto'), findsNothing);
    await tester.tap(find.text('Escolher imagem'));
    await tester.pumpAndSettle();
    expect(circulo().foregroundImage, isNotNull);

    await tester.tap(find.byTooltip('Trocar foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover foto'));
    await tester.pumpAndSettle();
    expect(circulo().foregroundImage, isNull);
  });
}
