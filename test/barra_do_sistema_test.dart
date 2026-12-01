import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/telas/boletos/envio_boleto.dart';
import 'package:avia/telas/cobrancas/envio_cobranca.dart';
import 'package:avia/telas/contas/nova_conta.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const tamanho = Size(360, 640);
  const barra = 48.0;
  final dia = DateTime(2030, 1, 10);

  Future<void> conferir(
    WidgetTester tester,
    void Function(BuildContext, CobrancaDetalhada) abrir,
    String ultimoItem, {
    bool comChave = false,
  }) async {
    tester.view
      ..physicalSize = tamanho
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(bottom: barra)
      ..viewPadding = const FakeViewPadding(bottom: barra);
    addTearDown(tester.view.reset);
    final banco = Banco(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final repositorio = Repositorio(banco);
    await repositorio.salvarPessoa(nome: 'Ana');
    final ana = (await banco.select(banco.pessoas).get()).last.id;
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Viagem',
        valorTotal: 40766,
        quantidade: 1,
        dataCompra: dia,
        primeiroVencimento: dia,
        partes: [Parte(pessoaId: ana, valor: 40766)],
      ),
    );
    if (comChave) {
      await repositorio.salvarChave(
        apelido: 'Principal',
        tipo: 'E-mail',
        chave: 'exemplo@avia.app',
        padrao: true,
      );
    }
    final item = (await tester.runAsync(
      () => repositorio.observarCobrancas().first,
    ))!.single;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bancoProvider.overrideWithValue(banco)],
        child: MaterialApp(
          home: Builder(
            builder: (contexto) => TextButton(
              onPressed: () => abrir(contexto, item),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(ultimoItem));
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.text(ultimoItem)).bottom,
      lessThanOrEqualTo(tamanho.height - barra),
    );
    await tester.tap(find.text(ultimoItem));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await banco.close();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('cobrança sem chave Pix fica acima da barra', (tester) async {
    await conferir(tester, abrirEnvioDeCobranca, 'Cadastrar chave Pix');
  });

  testWidgets('cobrança com chave Pix fica acima da barra', (tester) async {
    await conferir(
      tester,
      abrirEnvioDeCobranca,
      '2. Enviar só a chave Pix',
      comChave: true,
    );
  });

  testWidgets('envio de boleto fica acima da barra', (tester) async {
    await conferir(
      tester,
      (contexto, _) => abrirEnvioDeBoleto(
        contexto,
        BoletoDetalhado(
          boleto: Boleto(
            id: 1,
            valorDigitado: false,
            descricao: 'Luz',
            vencimento: dia,
            linhaDigitavel: '1',
            quemArca: QuemArca.familia,
          ),
        ),
      ),
      '2. Enviar só o código',
    );
  });

  testWidgets('escolha de nova conta fica acima da barra', (tester) async {
    await conferir(
      tester,
      (contexto, _) => abrirNovaConta(contexto),
      'Buscar no Gmail',
    );
  });
}
