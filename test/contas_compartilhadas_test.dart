import 'package:avia/core/datas.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/resumo.dart';
import 'package:avia/servicos/parcelas_compartilhadas.dart';
import 'package:avia/telas/boletos/item_boleto.dart';
import 'package:avia/telas/contas/item_compartilhada.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'telas_largas_test.dart' hide main;

class _CanalFalso implements CanalCompartilhado {
  _CanalFalso({this.itens = const [], this.avisos = const []});

  final List<ParcelaCompartilhada> itens;
  final List<ParcelaCompartilhada> avisos;
  final publicados = <List<BoletoDetalhado>>[];
  final avisados = <String>[];

  @override
  Stream<List<ParcelaCompartilhada>> recebidas(String meuEmail) =>
      Stream.value(itens);

  @override
  Stream<List<ParcelaCompartilhada>> avisadas(String meuId) =>
      Stream.value(avisos);

  @override
  Future<void> publicar({
    required String credorId,
    required String credorNome,
    required String credorEmail,
    required List<CobrancaDetalhada> cobrancas,
    required List<BoletoDetalhado> boletos,
    String? credorPix,
  }) async => publicados.add(boletos);

  @override
  Future<void> avisarPagamento(
    ParcelaCompartilhada item,
    DateTime? quando,
  ) async => avisados.add(item.id);
}

void main() {
  final hoje = somenteDia(DateTime.now());

  late Banco banco;
  late Repositorio repositorio;

  setUp(() {
    banco = bancoDeTeste();
    repositorio = Repositorio(banco);
  });

  Future<int> pessoa(String nome, {String? email}) async {
    await repositorio.salvarPessoa(nome: nome, email: email);
    return (await banco.select(banco.pessoas).get())
        .firstWhere((p) => p.nome == nome)
        .id;
  }

  Future<int> conta(
    String nome, {
    int? responsavel,
    int? valor = 9000,
    QuemArca quemArca = QuemArca.familia,
    DateTime? pagoEm,
  }) => repositorio.salvarBoleto(
    BoletosCompanion.insert(
      descricao: nome,
      valorCentavos: Value(valor),
      quemArca: quemArca,
      vencimento: hoje,
      responsavelId: Value(responsavel),
      chavePix: const Value('luz@exemplo.com'),
      pagoEm: Value(pagoEm),
    ),
  );

  Future<Map<String, Map<String, Object?>>> publicar([
    Set<String> publicadas = const {},
  ]) async => contasParaPublicar(
    credorId: 'u1',
    credorNome: 'Ana',
    credorEmail: 'Ana@exemplo.com',
    boletos: await repositorio.observarBoletos().first,
    publicadas: publicadas,
  );

  test('só publica a conta de outra pessoa com e-mail', () async {
    final bia = await pessoa('Bia', email: 'bia@exemplo.com');
    final semEmail = await pessoa('Caio');
    final euMesma = await pessoa('Outra conta minha', email: 'ana@exemplo.com');
    final luz = await conta('Luz', responsavel: bia);
    await conta('Minha');
    await conta('Do Caio', responsavel: semEmail);
    await conta('Meu e-mail', responsavel: euMesma);

    final docs = await publicar();
    expect(docs.keys, [idDaConta('u1', luz)]);
    final item = parcelaDeMapa(docs.keys.single, docs.values.single)!;
    expect(item.devedorEmail, 'bia@exemplo.com');
    expect(item.titulo, 'Luz');
    expect(item.saldo, 9000);
    expect(item.vencimento, hoje);
    expect(item.pix, 'luz@exemplo.com');
    expect(item.ehConta, isTrue);
    expect(item.quitada, isFalse);
    await banco.close();
  });

  test('conta paga só continua se já tinha sido publicada', () async {
    final bia = await pessoa('Bia', email: 'bia@exemplo.com');
    final luz = await conta('Luz', responsavel: bia, pagoEm: hoje);
    expect(await publicar(), isEmpty);

    final id = idDaConta('u1', luz);
    final docs = await publicar({id});
    expect(parcelaDeMapa(id, docs[id]!)!.quitada, isTrue);
    await banco.close();
  });

  test('conta sem valor chega em aberto; dinheiro de quem lançou não soma', () {
    ParcelaCompartilhada item(Map<String, Object?> extra) =>
        parcelaDeMapa('u1_b1', {
          'tipo': 'conta',
          'credorId': 'u1',
          'credorNome': 'Ana',
          'descricao': 'Luz',
          'valor': 9000,
          'pago': false,
          'vencimento': dataParaTexto(hoje),
          ...extra,
        })!;
    final semValor = item({'valor': null});
    expect(semValor.semValor, isTrue);
    expect(semValor.quitada, isFalse);

    final resumo = montarResumo(
      boletos: const [],
      cobrancas: const [],
      hoje: hoje,
      compartilhadas: [
        item({}),
        semValor,
        item({'dinheiroDoCredor': true}),
        item({'pago': true, 'recebido': 9000}),
      ],
    );
    expect(resumo.hoje.compartilhadas, hasLength(3));
    expect(resumo.totalDoMes, 9000);
  });

  testWidgets('quem paga vê a conta no Início e em Movimentos, e avisa', (
    tester,
  ) async {
    final canal = _CanalFalso(
      itens: [
        parcelaDeMapa('u2_b7', {
          'tipo': 'conta',
          'credorId': 'u2',
          'credorNome': 'Bia',
          'descricao': 'Luz da casa',
          'valor': 9000,
          'pago': false,
          'vencimento': dataParaTexto(hoje),
        })!,
      ],
    );
    await abrirEm(tester, celular, banco, canal: canal);
    expect(find.text('Luz da casa'), findsOneWidget);
    // Banco vazio não pode apagar o que os outros já receberam.
    expect(canal.publicados, isEmpty);

    await tester.tap(find.text('Movimentos'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemCompartilhada), findsOneWidget);
    await tester.tap(find.text('Já paguei'));
    await tester.pumpAndSettle();
    expect(canal.avisados, ['u2_b7']);
    await fecharApp(tester, banco);
  });

  testWidgets('quem lançou publica a conta e vê o aviso de pagamento', (
    tester,
  ) async {
    final bia = await pessoa('Bia', email: 'bia@exemplo.com');
    final luz = await conta('Luz da casa', responsavel: bia);
    final canal = _CanalFalso(
      avisos: [
        parcelaDeMapa(idDaConta('u1', luz), {
          'tipo': 'conta',
          'credorId': 'u1',
          'descricao': 'Luz da casa',
          'valor': 9000,
          'pago': false,
          'avisadoEm': dataParaTexto(hoje),
          'vencimento': dataParaTexto(hoje),
        })!,
      ],
    );
    await abrirEm(tester, celular, banco, canal: canal);
    expect(canal.publicados.last.single.boleto.id, luz);

    // No Início o filtro abre em "Eu"; em Movimentos aparece tudo.
    await tester.tap(find.text('Movimentos'));
    await tester.pumpAndSettle();
    expect(find.text('Avisou que pagou'), findsOneWidget);

    await tester.tap(find.byType(ItemBoleto));
    await tester.pumpAndSettle();
    expect(
      find.text('Aparece no Avia! de Bia (bia@exemplo.com)'),
      findsOneWidget,
    );
    await fecharApp(tester, banco);
  });
}
