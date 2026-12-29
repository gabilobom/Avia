import 'dart:async';
import 'dart:typed_data';

import 'package:avia/app/avia_app.dart';
import 'package:avia/app/extras.dart';
import 'package:avia/app/indices.dart';
import 'package:avia/dominio/indices.dart';
import 'package:avia/dominio/mensagens.dart';
import 'package:avia/dominio/resumo_da_tela.dart';
import 'package:avia/telas/comum/cores.dart';
import 'package:avia/servicos/indices.dart';
import 'package:avia/servicos/aparelho.dart';
import 'package:avia/servicos/bloqueio.dart';
import 'package:avia/servicos/compartilhados.dart';
import 'package:avia/servicos/nuvem.dart';
import 'package:avia/servicos/widget_da_tela.dart';
import 'package:avia/app/provedores.dart';
import 'package:avia/app/rotina.dart';
import 'package:avia/core/datas.dart';
import 'package:avia/telas/cobrancas/formulario_compra.dart';
import 'package:avia/telas/pessoas/meios_da_pessoa.dart';
import 'package:avia/telas/comum/valores.dart';
import 'package:avia/dominio/avisos.dart';
import 'package:avia/servicos/arquivos.dart';
import 'package:avia/servicos/avisos.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/servicos/autenticacao.dart';
import 'package:avia/servicos/convites.dart';
import 'package:avia/telas/comum/componentes.dart';
import 'package:drift/drift.dart' show DatabaseConnection, OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConvitesFalsos implements Convites {
  ConvitesFalsos({this.acesso = Acesso.dono});

  Acesso acesso;
  Exception? falha;
  final convidadosAtuais = <String>{'amiga@exemplo.com'};

  @override
  Future<Acesso> verificar(String email) async {
    if (falha case final erro?) throw erro;
    return acesso;
  }

  @override
  Stream<List<Convidado>> convidados() => Stream.value([
    const Convidado(email: 'ana@exemplo.com', dono: true),
    for (final email in convidadosAtuais) Convidado(email: email, dono: false),
  ]);

  @override
  Future<void> convidar(String email) async => convidadosAtuais.add(email);

  @override
  Future<void> remover(String email) async => convidadosAtuais.remove(email);
}

class ContaFalsa implements Autenticacao {
  ContaFalsa(this.atual);

  Exception? falhaAoConfirmar;
  var excluida = false;

  @override
  Future<void> confirmar() async {
    if (falhaAoConfirmar case final erro?) throw erro;
  }

  @override
  Future<void> excluir() async {
    excluida = true;
    await sair();
  }

  Usuario? atual;
  Exception? falha;
  final _mudancas = StreamController<Usuario?>.broadcast();

  @override
  Stream<Usuario?> get mudancas async* {
    yield atual;
    yield* _mudancas.stream;
  }

  @override
  Future<void> entrar() async {
    if (falha case final erro?) throw erro;
    atual = const Usuario(id: 'u1', email: 'ana@exemplo.com');
    _mudancas.add(atual);
  }

  @override
  Future<void> sair() async {
    atual = null;
    _mudancas.add(null);
  }
}

class AvisosFalsos implements Avisos {
  var agendados = <Aviso>[];
  var testes = 0;
  var cancelamentos = 0;

  @override
  Future<bool> pedirPermissao() async => true;

  @override
  Future<void> reagendar(List<Aviso> lista) async => agendados = lista;

  @override
  Future<void> cancelar() async => cancelamentos++;

  @override
  Future<void> testar() async => testes++;

  @override
  Future<void> testarEm(Duration atraso) async => testes++;

  var notificacoesAbertas = true;

  @override
  Future<bool> notificacoesLiberadas() async => notificacoesAbertas;

  var exatoLiberado = false;
  var pedidosDeExato = 0;

  @override
  Future<bool> alarmeExatoLiberado() async => exatoLiberado;

  @override
  Future<void> pedirAlarmeExato() async => pedidosDeExato++;

  final acoesDoAviso = StreamController<String>.broadcast();

  @override
  Stream<String> get acoes => acoesDoAviso.stream;
}

class WidgetFalso implements WidgetDaTela {
  final gastos = StreamController<void>.broadcast();

  @override
  Stream<void> get pedidosDeGasto => gastos.stream;

  var aceitaFixar = true;
  var pedidosDeFixar = 0;

  @override
  Future<bool> fixar() async {
    pedidosDeFixar++;
    return aceitaFixar;
  }

  String? titulo;

  @override
  Future<void> atualizar(ResumoDaTela resumo) async => titulo = resumo.titulo;
}

class ArquivosFalsos implements ArquivosDeBackup {
  var copiasApagadas = false;

  @override
  Future<void> apagarCopias() async => copiasApagadas = true;

  String? compartilhado;
  String? paraEscolher;
  String? copia;

  @override
  Future<bool> compartilhar(String nome, String conteudo) async {
    compartilhado = conteudo;
    return true;
  }

  @override
  Future<String?> escolher() async => paraEscolher;

  @override
  Future<void> guardarCopia(String nome, String conteudo) async =>
      copia = conteudo;
}

const linhaDeConsumo = '846700000017435900240209024050002435842210108119';

class NuvemFalsa implements Nuvem {
  String? salvo;
  var emails = <EmailDeConta>[];

  @override
  Future<void> enviarBackup(
    String conteudo, {
    required bool podePerguntar,
  }) async => salvo = conteudo;

  @override
  Future<String?> baixarBackup() async => salvo;

  @override
  Future<List<EmailDeConta>> buscarContasNoGmail() async => emails;
}

class BloqueioFalso implements Bloqueio {
  var aceitar = true;

  @override
  Future<bool> disponivel() async => true;

  @override
  Future<bool> autenticar() async => aceitar;
}

class CompartilhadosFalsos implements Compartilhados {
  final itens = StreamController<ItemRecebido>.broadcast();

  @override
  Stream<ItemRecebido> receber() => itens.stream;
}

class AparelhoFalso implements Aparelho {
  var texto = '';
  var ocultou = false;

  @override
  Future<String> textoDoPdf(Uint8List dados) async => texto;

  @override
  Future<void> ocultarNaPrevia(bool ocultar) async => ocultou = ocultar;

  @override
  Future<String> versao() async => '3.3.0';

  var abriuBateria = false;
  var naoPerturbe = false;
  String? canalAberto;

  @override
  Future<EstadoDosAvisos> estadoDosAvisos() async =>
      EstadoDosAvisos(naoPerturbe: naoPerturbe, bateriaLivre: abriuBateria);

  @override
  Future<void> abrirCanalDeAvisos(String canal) async => canalAberto = canal;

  @override
  Future<void> abrirAjusteDeBateria() async => abriuBateria = true;
}

/// CDI de 0,05% em todo dia do período: teste de tela não usa a internet.
class IndicesFalsos implements FonteDeIndices {
  @override
  Future<Map<DateTime, double>> buscar(
    SerieDoBc serie,
    DateTime de,
    DateTime ate,
  ) async => {
    for (var dia = de; !dia.isAfter(ate); dia = somarDias(dia, 1)) dia: 0.05,
  };
}

void main() {
  late Banco banco;
  late ContaFalsa conta;
  late AvisosFalsos avisos;
  late ArquivosFalsos arquivos;
  late NuvemFalsa nuvem;
  late BloqueioFalso bloqueio;
  late CompartilhadosFalsos compartilhados;
  late AparelhoFalso aparelho;
  late WidgetFalso widgetFalso;
  late ConvitesFalsos convites;

  setUp(() {
    convites = ConvitesFalsos();
    widgetFalso = WidgetFalso();
    nuvem = NuvemFalsa();
    bloqueio = BloqueioFalso();
    compartilhados = CompartilhadosFalsos();
    aparelho = AparelhoFalso();
    avisos = AvisosFalsos();
    arquivos = ArquivosFalsos();
    conta = ContaFalsa(const Usuario(id: 'u1', email: 'ana@exemplo.com'));
    SharedPreferences.setMockInitialValues({'nuvem_ativa': false});
    banco = Banco(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  Future<void> abrir(WidgetTester tester, {List<Uri>? links}) async {
    tester.view.physicalSize = const Size(412, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          autenticacaoProvider.overrideWithValue(conta),
          convitesProvider.overrideWithValue(convites),
          avisosProvider.overrideWithValue(avisos),
          arquivosProvider.overrideWithValue(arquivos),
          nuvemProvider.overrideWithValue(nuvem),
          bloqueioProvider.overrideWithValue(bloqueio),
          compartilhadosProvider.overrideWithValue(compartilhados),
          aparelhoProvider.overrideWithValue(aparelho),
          fonteDeIndicesProvider.overrideWithValue(IndicesFalsos()),
          widgetDaTelaProvider.overrideWithValue(widgetFalso),
          bancoProvider.overrideWithValue(banco),
          abrirLinkProvider.overrideWithValue((link) async {
            links?.add(link);
            return true;
          }),
        ],
        child: const AviaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fechar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await banco.close();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

  Future<void> abrirNova(WidgetTester tester, String tipo) async {
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tipo));
    await tester.pumpAndSettle();
  }

  /// Ajustes mora no menu da conta: o Início não tem mais engrenagem
  /// própria, para não haver dois caminhos para a mesma tela.
  Future<void> abrirAjustes(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
  }

  Future<void> tocarEm(WidgetTester tester, Finder alvo) async {
    await tester.scrollUntilVisible(
      alvo,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  testWidgets('abre a tela inicial sem contas', (tester) async {
    await abrir(tester);

    expect(find.byType(LogoAvia), findsOneWidget);
    expect(find.text('Nenhuma conta cadastrada.'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('quem não tem convite não entra no app', (tester) async {
    convites.acesso = Acesso.semConvite;
    await abrir(tester);

    expect(find.text('Acesso só por convite'), findsOneWidget);
    expect(find.textContaining('ana@exemplo.com'), findsOneWidget);
    expect(find.byType(LogoAvia), findsOneWidget);
    expect(find.text('Nenhuma conta cadastrada.'), findsNothing);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Avia! v3.3.0'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('sem internet e sem convite guardado pede para tentar de novo', (
    tester,
  ) async {
    convites.falha = Exception('offline');
    await abrir(tester);

    expect(find.text('Sem conexão'), findsOneWidget);

    convites.falha = null;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma conta cadastrada.'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('dono convida e remove pessoas em Ajustes', (tester) async {
    await abrir(tester);

    await abrirAjustes(tester);
    await tocarEm(tester, find.text('Segurança e acesso'));
    await tocarEm(tester, find.text('Quem pode entrar'));
    await tester.pumpAndSettle();
    expect(find.text('amiga@exemplo.com'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Nova@Gmail.com');
    await tester.tap(find.byTooltip('Convidar'));
    await tester.pumpAndSettle();
    expect(convites.convidadosAtuais, contains('nova@gmail.com'));

    await tester.enterText(find.byType(TextField), 'sem-arroba');
    await tester.tap(find.byTooltip('Convidar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('e-mail válido'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover').first);
    await tester.pumpAndSettle();
    expect(convites.convidadosAtuais, hasLength(1));

    await fechar(tester);
  });

  testWidgets('convidado comum não vê a lista de convites', (tester) async {
    convites.acesso = Acesso.convidado;
    await abrir(tester);

    await abrirAjustes(tester);
    await tocarEm(tester, find.text('Segurança e acesso'));
    expect(find.text('Quem pode entrar'), findsNothing);

    await fechar(tester);
  });

  testWidgets('troca para o tema escuro e lembra a escolha', (tester) async {
    await abrir(tester);

    await tester.tap(find.byTooltip('Conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aparência'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    final contexto = tester.element(find.byType(LogoAvia));
    expect(Theme.of(contexto).brightness, Brightness.dark);
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getString('tema'), 'dark');

    await fechar(tester);
  });

  testWidgets('pede login, mostra o erro e entra com a conta Google', (
    tester,
  ) async {
    conta
      ..atual = null
      ..falha = const EntradaCancelada();
    await abrir(tester);

    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.byType(Principal), findsNothing);

    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();
    expect(find.text('Entrada cancelada.'), findsOneWidget);

    conta.falha = null;
    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();
    expect(find.byType(Principal), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('sai da conta e volta para o login', (tester) async {
    await abrir(tester);

    await tester.tap(find.byTooltip('Conta'));
    await tester.pumpAndSettle();
    expect(find.text('ana@exemplo.com'), findsOneWidget);
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.byType(Principal), findsNothing);
    expect(avisos.cancelamentos, greaterThan(0));

    await fechar(tester);
  });

  testWidgets('agenda avisos e faz e restaura o backup', (tester) async {
    await abrir(tester);
    final repositorio = Repositorio(banco);
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Água',
        vencimento: somarDias(DateTime.now(), 3),
        quemArca: QuemArca.familia,
      ),
    );
    await tester.pumpAndSettle();

    expect(avisos.agendados, isNotEmpty);
    expect(find.text('Faça seu primeiro backup'), findsOneWidget);

    Future<void> tocar(Finder alvo) => tocarEm(tester, alvo);

    aparelho.naoPerturbe = true;
    await abrirAjustes(tester);
    await tocar(find.text('Avisos e notificações'));
    await tocar(find.text('Liberar o Avia!'));
    expect(aparelho.canalAberto, canalDosAvisos);
    await tocar(find.text('Liberar'));
    expect(avisos.pedidosDeExato, 1);
    await tocar(find.text('Ajustar'));
    expect(aparelho.abriuBateria, isTrue);
    await tocar(find.text('Testar notificação'));
    expect(avisos.testes, 1);
    await tocar(find.text('Testar em 5s (minimize o app)'));
    expect(avisos.testes, 2);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    await tocar(find.text('Backup e Google Drive'));
    await tocar(find.text('Fazer backup'));
    expect(arquivos.compartilhado, contains('Água'));
    expect(
      find.textContaining('Último backup', skipOffstage: false),
      findsOneWidget,
    );

    final id = (await banco.select(banco.boletos).getSingle()).id;
    await repositorio.excluirBoleto(id);
    arquivos.paraEscolher = arquivos.compartilhado;
    await tocar(find.text('Restaurar backup'));
    await tocar(find.text('Substituir'));

    expect(arquivos.copia, isNotNull);
    expect((await banco.select(banco.boletos).getSingle()).descricao, 'Água');

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    await tocar(find.text('Avisos e notificações'));
    await tester.tap(find.text('Receber lembretes'));
    await tester.pumpAndSettle();
    expect(avisos.agendados, isEmpty);

    await fechar(tester);
  });

  testWidgets('cria boleto mensal e o próximo aparece sozinho', (tester) async {
    await abrir(tester);
    Future<void> tocar(Finder alvo) async {
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    await abrirNova(tester, 'Conta a pagar');
    await tester.enterText(campo('Conta'), 'Internet');
    await tocar(find.text('Toque para escolher'));
    await tocar(find.text('OK'));
    await tocar(find.text('Não repete'));
    await tocar(find.text('Todo mês').last);
    await tocar(find.text('Salvar'));

    final salvos = await banco.select(banco.boletos).get();
    expect(salvos, hasLength(2));
    expect(salvos.map((b) => b.recorrenciaId).toSet(), hasLength(1));

    await fechar(tester);
  });

  testWidgets('conta semanal com número de vezes entra inteira', (
    tester,
  ) async {
    await abrir(tester);
    Future<void> tocar(Finder alvo) async {
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    await abrirNova(tester, 'Conta a pagar');
    await tester.enterText(campo('Conta'), 'Liliane');
    await tocar(find.text('Toque para escolher'));
    await tocar(find.text('OK'));
    await tocar(find.text('Não repete'));
    await tocar(find.text('Toda semana').last);
    final vezes = campo('Quantas vezes, contando esta (opcional)');
    await tester.enterText(vezes, '10');
    await tester.pumpAndSettle();
    expect(find.textContaining('As 10 contas entram'), findsOneWidget);
    await tester.enterText(vezes, '1');
    await tocar(find.text('Salvar'));
    expect(find.text('De 2 a 120'), findsOneWidget);
    await tester.enterText(vezes, '10');
    await tocar(find.text('Salvar'));

    expect(await banco.select(banco.boletos).get(), hasLength(10));

    await fechar(tester);
  });

  testWidgets('lança só o total da fatura pelo menu Adicionar', (tester) async {
    await Repositorio(banco).salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Neon',
        fechamento: 5,
        vencimento: 12,
      ),
    );
    await abrir(tester);
    await abrirNova(tester, 'Fatura do mês');
    await tester.enterText(campo('Total da fatura'), '890,50');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final fatura = (await banco.select(banco.boletos).get()).single;
    expect(fatura.valorCentavos, 89050);
    expect(fatura.valorDigitado, isTrue);

    // No celular os cartões ficam ao deslizar para o lado.
    await tester.drag(find.text('A receber no mês'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neon'));
    await tester.pumpAndSettle();
    expect(
      find.text('Só o total foi lançado, sem as compras.'),
      findsOneWidget,
    );

    await fechar(tester);
  });

  testWidgets('lança a fatura de vários cartões e vê os gastos por mês', (
    tester,
  ) async {
    final repositorio = Repositorio(banco);
    for (final nome in ['Caixa', 'Inter', 'Neon']) {
      await repositorio.salvarCartao(
        CartoesDeCreditoCompanion.insert(
          nome: nome,
          fechamento: 5,
          vencimento: 12,
        ),
      );
    }
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 100000,
      data: DateTime.now(),
    );
    await abrir(tester);
    await tester.drag(find.text('A receber no mês'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lançar faturas'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextField);
    expect(campos, findsNWidgets(3));
    await tester.enterText(campos.at(0), '100');
    await tester.enterText(campos.at(2), '250,50');
    await tester.tap(find.text('Salvar faturas'));
    await tester.pumpAndSettle();

    expect(find.text('2 faturas lançadas'), findsOneWidget);
    final faturas = await banco.select(banco.boletos).get();
    expect(
      faturas.map((b) => b.valorCentavos),
      unorderedEquals([10000, 25050]),
    );
    expect(faturas.every((b) => b.valorDigitado), isTrue);
    expect(find.textContaining('350,50'), findsOneWidget);

    await tester.tap(find.byTooltip('Mudar a cor').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Cor 3'));
    await tester.pumpAndSettle();
    final caixa = await (banco.select(
      banco.cartoesDeCredito,
    )..where((c) => c.nome.equals('Caixa'))).getSingle();
    expect(caixa.cor, coresDisponiveis[2].toARGB32());
    // Pintar não mexe no resto do cartão.
    expect(caixa.fechamento, 5);

    await tester.tap(find.byTooltip('Gastos por mês').last);
    await tester.pumpAndSettle();
    expect(find.text('Gastos nos cartões'), findsOneWidget);
    expect(find.text('Caixa'), findsOneWidget);
    expect(find.text('Neon'), findsOneWidget);
    await tester.tap(find.text('Por ano'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await fechar(tester);
  });

  testWidgets('conta do mês que vem pergunta de qual mês sai', (tester) async {
    await abrir(tester);
    final hoje = somenteDia(DateTime.now());
    final vence = DateTime(hoje.year, hoje.month + 1, 2);
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Habitação',
        valorCentavos: const Value(50300),
        vencimento: vence,
        quemArca: QuemArca.eu,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();
    Future<Boleto> conta() => banco.select(banco.boletos).getSingle();

    // Desistir não marca nada.
    await tocarEm(tester, find.text('Pago'));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect((await conta()).pagoEm, isNull);

    await tocarEm(tester, find.text('Pago'));
    await tester.tap(
      find.widgetWithText(FilledButton, 'De ${nomeDoMes(hoje)}'),
    );
    await tester.pumpAndSettle();
    expect((await conta()).pagoEm, hoje);
    expect((await conta()).mesDoOrcamento, competenciaDe(hoje));
    expect(find.textContaining('no orçamento de'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('Início troca a lista pelo calendário e guarda a escolha', (
    tester,
  ) async {
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Água',
        vencimento: somenteDia(DateTime.now()),
        quemArca: QuemArca.eu,
      ),
    );
    await abrir(tester);
    await tocarEm(tester, find.text('Calendário'));
    expect(find.text('Toque em um dia para ver as contas.'), findsOneWidget);
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getBool('inicio_calendario'), isTrue);

    await fechar(tester);
  });

  testWidgets('atualiza vários investimentos numa tela só', (tester) async {
    final repositorio = Repositorio(banco);
    for (final nome in ['Cofre A', 'Cofre B', 'Cofre C']) {
      await repositorio.salvarInvestimento(
        InvestimentosCompanion(
          nome: Value(nome),
          aplicadoEm: Value(somenteDia(DateTime.now())),
        ),
        aporteInicial: 100000,
      );
    }
    await abrir(tester);
    await tocarEm(tester, find.text('Atualizar valores'));
    final campos = find.byType(TextField);
    expect(campos, findsNWidgets(3));
    await tester.enterText(campos.at(0), '1100');
    await tester.enterText(campos.at(2), '1200');
    await tester.tap(find.text('Salvar valores'));
    await tester.pumpAndSettle();
    expect(find.text('2 valores atualizados'), findsOneWidget);
    Future<List<Investimento>> investimentos() => (banco.select(
      banco.investimentos,
    )..orderBy([(i) => OrderingTerm.asc(i.nome)])).get();
    final salvos = await investimentos();
    expect(salvos.map((i) => i.valorAtual), [110000, null, 120000]);

    // A cor também muda daqui.
    await tester.tap(find.byTooltip('Mudar a cor').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Cor 3'));
    await tester.pumpAndSettle();
    expect((await investimentos()).first.cor, coresDisponiveis[2].toARGB32());

    await fechar(tester);
  });

  testWidgets('PDF compartilhado vira boleto com anexo', (tester) async {
    aparelho.texto = 'Pague com $linhaDeConsumo até amanhã';
    await abrir(tester);

    compartilhados.itens.add(
      ItemRecebido.pdf('conta_de_luz.pdf', Uint8List.fromList([1, 2, 3])),
    );
    await tester.pumpAndSettle();

    expect(find.text('conta de luz'), findsOneWidget);
    expect(find.text('143,59'), findsOneWidget);
    expect(await banco.select(banco.boletos).get(), isEmpty);

    await tester.ensureVisible(find.text('Toque para escolher'));
    await tester.tap(find.text('Toque para escolher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final boleto = await banco.select(banco.boletos).getSingle();
    expect(boleto.linhaDigitavel, linhaDeConsumo);
    expect((await banco.select(banco.anexos).getSingle()).boletoId, boleto.id);

    await fechar(tester);
  });

  testWidgets('mostra o boleto achado no Gmail sem salvar sozinho', (
    tester,
  ) async {
    aparelho.texto = linhaDeConsumo;
    nuvem.emails = [
      EmailDeConta(
        remetente: 'contas@exemplo.com',
        assunto: 'Sua fatura',
        texto: '',
        pdfs: [
          PdfDoEmail(nome: 'fatura.pdf', dados: Uint8List.fromList([1])),
        ],
      ),
      const EmailDeConta(
        remetente: 'agua@exemplo.com',
        assunto: 'Conta de água',
        texto: 'Pague pela linha digitável:\n$linhaDeConsumo',
      ),
    ];
    await abrir(tester);

    await abrirNova(tester, 'Buscar no Gmail');
    await tester.tap(find.text('Buscar boletos'));
    await tester.pumpAndSettle();

    expect(find.textContaining('contas@exemplo.com'), findsOneWidget);
    expect(find.textContaining('agua@exemplo.com'), findsOneWidget);
    expect(await banco.select(banco.boletos).get(), isEmpty);

    await fechar(tester);
  });

  testWidgets('botão de visibilidade esconde e mostra os valores', (
    tester,
  ) async {
    addTearDown(() => valoresOcultos = false);
    await abrir(tester);
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        vencimento: somarDias(DateTime.now(), 2),
        valorCentavos: const Value(123456),
        quemArca: QuemArca.eu,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'R\$\s*\d').hasMatch(w.data ?? ''),
      ),
      findsWidgets,
    );

    await tester.tap(find.byTooltip('Ocultar valores'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'R\$\s*\d').hasMatch(w.data ?? ''),
      ),
      findsNothing,
    );
    expect(find.textContaining('••••'), findsWidgets);
    expect(find.byTooltip('Mostrar valores'), findsOneWidget);

    await tester.tap(find.byTooltip('Mostrar valores'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'R\$\s*\d').hasMatch(w.data ?? ''),
      ),
      findsWidgets,
    );

    await fechar(tester);
  });

  testWidgets('minhas entradas não aparecem como de outra pessoa', (
    tester,
  ) async {
    await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    await Repositorio(banco).salvarEntrada(
      descricao: 'Salário',
      valor: 350000,
      data: somenteDia(DateTime.now()),
    );
    await abrir(tester);
    expect(find.textContaining('de salário e entradas'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Ana'));
    await tester.pumpAndSettle();
    expect(find.textContaining('de salário e entradas'), findsNothing);
    expect(find.textContaining('3.500,00'), findsNothing);
    // A tela de detalhe usa o mesmo recorte do número.
    await tester.tap(find.text('A receber no mês'));
    await tester.pumpAndSettle();
    expect(find.text('Nada a receber neste mês.'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    for (final meu in ['Eu', 'Todos']) {
      await tester.tap(find.widgetWithText(ChoiceChip, meu));
      await tester.pumpAndSettle();
      expect(find.textContaining('de salário e entradas'), findsOneWidget);
    }
    await fechar(tester);
  });

  testWidgets('início mostra cartões e contas e filtra por pessoa', (
    tester,
  ) async {
    await abrir(tester);
    final ana = await banco
        .into(banco.pessoas)
        .insert(PessoasCompanion.insert(nome: 'Ana'));
    final repo = Repositorio(banco);
    await repo.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank da Ana',
        fechamento: 5,
        vencimento: 12,
        pessoaId: Value(ana),
      ),
    );
    await repo.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Cartão do Eu',
        fechamento: 1,
        vencimento: 8,
      ),
    );
    await repo.salvarContaBancaria(
      ContasBancariasCompanion.insert(
        nome: 'Itaú da Ana',
        banco: const Value('itau'),
        pessoaId: Value(ana),
      ),
    );
    await tester.pumpAndSettle();

    // O Início abre em mim: o que é da Ana só aparece ao pedir.
    expect(find.text('Cartões'), findsOneWidget);
    expect(find.text('Cartão do Eu'), findsOneWidget);
    expect(find.text('Itaú da Ana'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Todos'));
    await tester.pumpAndSettle();
    expect(find.text('Itaú da Ana'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Ana'));
    await tester.pumpAndSettle();
    expect(find.text('Nubank da Ana'), findsOneWidget);
    expect(find.text('Melhor compra: dia 6'), findsOneWidget);
    expect(find.text('Cartão do Eu'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Eu'));
    await tester.pumpAndSettle();
    expect(find.text('Nubank da Ana'), findsNothing);
    expect(find.text('Cartão do Eu'), findsOneWidget);
    expect(find.text('Itaú da Ana'), findsNothing);

    await fechar(tester);
  });

  testWidgets('abre finanças, liga o bloqueio e salva no Drive', (
    tester,
  ) async {
    await abrir(tester);
    await Repositorio(
      banco,
    ).salvarEntrada(descricao: 'Salário', valor: 100000, data: DateTime.now());

    await tester.tap(find.text('Finanças'));
    await tester.pumpAndSettle();
    expect(find.text('Sobra prevista'), findsOneWidget);

    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    await abrirAjustes(tester);
    await tocarEm(tester, find.text('Backup e Google Drive'));
    await tocarEm(tester, find.text('Salvar no Drive agora'));
    expect(nuvem.salvo, contains('Salário'));
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    await tocarEm(tester, find.text('Segurança e acesso'));
    await tocarEm(tester, find.text('Bloquear com digital ou senha'));
    expect(aparelho.ocultou, isTrue);

    await fechar(tester);
  });

  testWidgets('com bloqueio ligado só abre depois de autenticar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'bloqueio': true});
    bloqueio.aceitar = false;
    await abrir(tester);

    expect(find.text('Desbloquear'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    bloqueio.aceitar = true;
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('cria grupo, divide um gasto por cotas e cobra', (tester) async {
    final links = <Uri>[];
    await abrir(tester, links: links);
    final repositorio = Repositorio(banco);
    await repositorio.salvarPessoa(nome: 'Alixandre', telefone: '85999990000');
    await repositorio.salvarPessoa(nome: 'Bia');

    Future<void> tocar(Finder alvo) async {
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    await tocar(find.text('Pessoas'));
    await tocar(find.text('Grupos'));
    await tocar(find.byType(FloatingActionButton));
    await tester.enterText(
      campo('Nome do grupo (ex.: Viagem de dezembro)'),
      'Jeri',
    );
    for (final nome in ['Eu', 'Alixandre', 'Bia']) {
      await tocar(find.widgetWithText(FilterChip, nome));
    }
    await tocar(find.byTooltip('Aumentar cotas de Alixandre'));
    await tocar(find.byTooltip('Aumentar cotas de Alixandre'));
    await tocar(find.byTooltip('Aumentar cotas de Eu'));
    expect(find.text('Total no grupo: 6 pessoa(s)'), findsOneWidget);
    await tocar(find.text('Salvar'));

    await tocar(find.text('Jeri'));
    await tocar(find.byType(FloatingActionButton));
    await tester.enterText(campo('Gasto (ex.: Hospedagem)'), 'Pousada');
    await tester.enterText(campo('Valor total'), '600,00');
    await tocar(find.text('Toque para escolher'));
    await tocar(find.text('OK'));
    await tocar(find.text('Salvar'));

    final cobrancas = await banco.select(banco.cobrancas).get();
    expect(cobrancas.map((c) => c.valor).toList()..sort(), [10000, 30000]);
    expect((await banco.select(banco.compras).getSingle()).grupoId, isNotNull);

    await tocar(find.widgetWithText(FilledButton, 'Cobrar').first);
    await tocar(find.text('1. Enviar cobrança'));
    expect(links.single.queryParameters['text'], contains('sua parte de Jeri'));
    await tocar(find.text('Enviei'));

    await fechar(tester);
  });

  testWidgets('escolhe mês e ano no painel e nas contas', (tester) async {
    await abrir(tester);
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'IPTU',
        vencimento: DateTime(2030, 3, 10),
        quemArca: QuemArca.eu,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.calendar_month));
    await tester.pumpAndSettle();
    final anos = 2030 - DateTime.now().year;
    for (var i = 0; i < anos; i++) {
      await tester.tap(find.byTooltip('Próximo ano'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.widgetWithText(ChoiceChip, 'mar'));
    await tester.pumpAndSettle();

    expect(find.text('março de 2030'), findsOneWidget);
    expect(find.text('IPTU'), findsOneWidget);

    await tester.tap(find.text('Movimentos'));
    await tester.pumpAndSettle();
    expect(find.text('março de 2030'), findsOneWidget);
    expect(find.text('IPTU'), findsOneWidget);

    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();
    expect(find.text('IPTU'), findsNothing);
    await tester.tap(find.text('Voltar para o mês atual'));
    await tester.pumpAndSettle();
    expect(find.text('março de 2030'), findsNothing);

    await fechar(tester);
  });

  testWidgets('Adiar no aviso escolhe a hora e agenda o lembrete de novo', (
    tester,
  ) async {
    await abrir(tester);
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(5000),
        vencimento: somenteDia(DateTime.now()),
        quemArca: QuemArca.eu,
      ),
    );
    await tester.pumpAndSettle();
    final id = (await banco.select(banco.boletos).getSingle()).id;
    expect(avisos.agendados.where((a) => a.titulo.contains('adiado')), isEmpty);

    avisos.acoesDoAviso.add('adiar:boleto:$id');
    await tester.pumpAndSettle();
    expect(find.text('Daqui a 1 hora'), findsOneWidget);
    expect(find.text('Escolher o horário'), findsOneWidget);
    await tester.tap(find.text('Daqui a 1 hora'));
    await tester.pumpAndSettle();

    // O lembrete adiado entrou no plano, com o mesmo botão de pagar.
    final adiado = avisos.agendados.singleWhere(
      (a) => a.titulo.contains('adiado'),
    );
    expect(adiado.acao, 'boleto:$id');
    expect(adiado.corpo, contains('Luz'));

    // Pago, o adiamento sai: não há mais o que lembrar.
    avisos.acoesDoAviso.add('boleto:$id');
    await tester.pumpAndSettle();
    expect(avisos.agendados.where((a) => a.titulo.contains('adiado')), isEmpty);

    await fechar(tester);
  });

  testWidgets('botão do aviso marca como pago e atualiza o widget', (
    tester,
  ) async {
    await abrir(tester);
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Luz',
        valorCentavos: const Value(5000),
        vencimento: somenteDia(DateTime.now()),
        quemArca: QuemArca.eu,
      ),
    );
    await tester.pumpAndSettle();
    expect(widgetFalso.titulo, contains('1 hoje'));

    final id = (await banco.select(banco.boletos).getSingle()).id;
    avisos.acoesDoAviso.add('boleto:$id');
    await tester.pumpAndSettle();

    expect((await banco.select(banco.boletos).getSingle()).pagoEm, isNotNull);
    expect(find.text('Luz marcado como pago'), findsOneWidget);
    expect(widgetFalso.titulo, 'Nada vence hoje');

    await fechar(tester);
  });

  testWidgets('"+ Gasto" do widget abre uma compra só, já com o cartão', (
    tester,
  ) async {
    await Repositorio(banco).salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank',
        fechamento: 5,
        vencimento: 12,
      ),
    );
    await abrir(tester);

    widgetFalso.gastos.add(null);
    await tester.pumpAndSettle();
    widgetFalso.gastos.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(FormularioCompra, skipOffstage: false), findsOneWidget);

    await tester.enterText(campo('O que foi comprado'), 'Café');
    await tester.enterText(campo('Valor total'), '12,50');
    await tocarEm(tester, find.text('Salvar'));
    final compra = (await banco.select(banco.compras).get()).single;
    expect(compra.valorTotal, 1250);
    expect(compra.cartaoId, isNotNull);
    expect(find.byType(FormularioCompra), findsNothing);

    // Depois de fechar, o botão volta a funcionar.
    widgetFalso.gastos.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(FormularioCompra), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('"+ Gasto" do widget respeita o bloqueio', (tester) async {
    SharedPreferences.setMockInitialValues({'bloqueio': true});
    bloqueio.aceitar = false;
    await abrir(tester);

    widgetFalso.gastos.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Desbloquear'), findsOneWidget);
    expect(find.byType(FormularioCompra), findsNothing);

    bloqueio.aceitar = true;
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();
    expect(find.byType(FormularioCompra), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('Ajustes põe o widget na tela inicial ou ensina o caminho', (
    tester,
  ) async {
    await abrir(tester);
    await abrirAjustes(tester);

    await tocarEm(tester, find.text('Widget na tela inicial'));
    expect(widgetFalso.pedidosDeFixar, 1);
    expect(find.textContaining('Segure o dedo'), findsNothing);

    widgetFalso.aceitaFixar = false;
    await tocarEm(tester, find.text('Widget na tela inicial'));
    expect(find.textContaining('Segure o dedo'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('busca contas de qualquer mês pelo nome', (tester) async {
    await abrir(tester);
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Condomínio',
        vencimento: DateTime(2031, 6, 1),
        quemArca: QuemArca.eu,
      ),
    );
    await tester.tap(find.text('Movimentos'));
    await tester.pumpAndSettle();
    expect(find.text('Condomínio'), findsNothing);

    // A lupa de Movimentos abre a busca do app, que acha em qualquer mês.
    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'condominio');
    await tester.pumpAndSettle();
    expect(find.text('Condomínio'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Condomínio'), findsNothing);

    await tester.tap(find.byTooltip('Calendário'));
    await tester.pumpAndSettle();
    expect(find.text('Toque em um dia para ver as contas.'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('gasto pago por outra pessoa entra no acerto', (tester) async {
    await abrir(tester);
    final repositorio = Repositorio(banco);
    await repositorio.salvarPessoa(nome: 'Bia');
    final pessoas = await banco.select(banco.pessoas).get();
    final grupo = await repositorio.salvarGrupo(
      nome: 'Serra',
      cotasPorPessoa: {pessoas[0].id: 1, pessoas[1].id: 1},
    );
    await repositorio.registrarPagamentoDeGrupo(
      grupoId: grupo,
      pagadorId: pessoas[1].id,
      descricao: 'Jantar',
      valor: 10000,
      data: DateTime.now(),
      partes: {pessoas[0].id: 5000, pessoas[1].id: 5000},
    );
    await tester.tap(find.text('Pessoas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grupos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Serra'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Você paga'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.textContaining('para Bia'), findsOneWidget);
    expect(find.textContaining('50,00'), findsWidgets);

    await fechar(tester);
  });

  testWidgets('cadastra uma pessoa', (tester) async {
    await abrir(tester);

    await tester.tap(find.text('Pessoas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Nome'), 'Ana');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Sem telefone'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('cadastra um boleto com data e marca como pago', (tester) async {
    await abrir(tester);

    await abrirNova(tester, 'Conta a pagar');
    await tester.enterText(campo('Conta'), 'Internet');
    await tester.enterText(campo('Valor (opcional)'), '119,90');
    await tester.tap(find.text('Toque para escolher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Vencem hoje'), findsOneWidget);
    expect(find.text('Internet'), findsOneWidget);

    await tester.tap(find.byTooltip('Marcar como pago'));
    await tester.pumpAndSettle();

    expect(find.text('Internet'), findsNothing);
    expect(find.text('Nada para resolver nos próximos dias.'), findsOneWidget);
    expect((await banco.select(banco.boletos).getSingle()).pagoEm, isNotNull);

    await fechar(tester);
  });

  testWidgets('abre os detalhes de cada total do início', (tester) async {
    await abrir(tester);

    await abrirNova(tester, 'Conta a pagar');
    await tester.enterText(campo('Conta'), 'Internet');
    await tester.enterText(campo('Valor (opcional)'), '119,90');
    await tester.tap(find.text('Toque para escolher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sai do meu dinheiro'));
    await tester.tap(find.text('Sai do meu dinheiro'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('A pagar no mês'));
    await tester.pumpAndSettle();
    expect(find.text('Boletos e faturas'), findsOneWidget);
    expect(find.text('Internet'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('A receber no mês'));
    await tester.pumpAndSettle();
    expect(find.text('Nada a receber neste mês.'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sobra do mês'));
    await tester.pumpAndSettle();
    expect(find.text('Como chega nesse número'), findsOneWidget);
    expect(find.text('Meus boletos'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    await fechar(tester);
  });

  testWidgets('desliza o início entre o painel e os cartões e contas', (
    tester,
  ) async {
    await abrir(tester);
    await Repositorio(banco).salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Cartão do Eu',
        fechamento: 1,
        vencimento: 8,
      ),
    );
    await Repositorio(
      banco,
    ).salvarEntrada(descricao: 'Salário', valor: 100000, data: DateTime.now());
    await tester.pumpAndSettle();

    expect(find.text('A receber no mês'), findsOneWidget);

    await tester.drag(find.text('A receber no mês'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Cartão do Eu'), findsOneWidget);
    expect(find.text('A receber no mês'), findsNothing);

    await tester.drag(find.text('Cartão do Eu'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('A receber no mês'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('entrada recebida sai do total e vira acumulado', (tester) async {
    await abrir(tester);
    await Repositorio(
      banco,
    ).salvarEntrada(descricao: 'Salário', valor: 500000, data: DateTime.now());
    await tester.pumpAndSettle();

    await tester.tap(find.text('A receber no mês'));
    await tester.pumpAndSettle();
    expect(find.text('Salário e entradas'), findsOneWidget);
    expect(find.text('Já recebido neste mês'), findsNothing);

    // Deslizar para a direita dá baixa, como nas outras listas.
    await tester.drag(find.text('Salário'), const Offset(400, 0));
    await tester.pumpAndSettle();

    expect(find.text('Já recebido neste mês'), findsOneWidget);
    expect(find.text('Salário e entradas'), findsNothing);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    // O número caiu, mas o que entrou continua à vista no cartão.
    expect(find.textContaining('5.000,00 já recebidos'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('cadastra um investimento, atualiza o valor e vê o rendimento', (
    tester,
  ) async {
    await abrir(tester);

    await abrirNova(tester, 'Investimento');
    await tester.enterText(campo('Nome'), 'CDB Banco X');
    await tester.enterText(campo('Quanto do CDI (%)'), '110');
    await tester.enterText(campo('Quanto aplicou'), '1000');
    await tester.enterText(campo('Quanto vale hoje (opcional)'), '1100');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Investimentos e cofrinhos'), findsOneWidget);
    expect(find.text('CDB Banco X'), findsOneWidget);
    expect(find.textContaining('110% do CDI'), findsOneWidget);
    expect(find.textContaining('(+10,00%)'), findsOneWidget);

    await tester.tap(find.text('Evolução'));
    await tester.pumpAndSettle();
    expect(find.text('Quanto rendeu'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('CDB Banco X'));
    await tester.pumpAndSettle();
    expect(find.text('Vale hoje'), findsOneWidget);
    expect(find.text('Evolução'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Aplicação de'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    await fechar(tester);
  });

  testWidgets('cofrinho e reserva aparecem junto dos cartões e contas', (
    tester,
  ) async {
    await Repositorio(banco).salvarReserva(nome: 'Emergência', meta: 500000);
    await abrir(tester);
    expect(find.text('Emergência'), findsOneWidget);
    expect(find.textContaining('Meta de'), findsOneWidget);

    await abrirNova(tester, 'Investimento');
    await tester.tap(find.text('CDB'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cofrinho').last);
    await tester.pumpAndSettle();
    await tester.enterText(campo('Nome'), 'Viagem');
    await tester.enterText(campo('Quanto do CDI (%)'), '100');
    await tester.enterText(campo('Quanto aplicou'), '300');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Viagem'), findsOneWidget);
    expect(find.textContaining('Cofrinho · 100% do CDI'), findsOneWidget);
    expect(find.text('Liquidez diária'), findsOneWidget);

    // A lista de cartões e contas mostra os dois também.
    final navegador = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navegador.push(
      MaterialPageRoute<void>(builder: (_) => const TelaMeusMeios()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Viagem'), findsOneWidget);
    expect(find.text('Emergência'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('CDB rende sozinho pelo CDI e pode ser resgatado inteiro', (
    tester,
  ) async {
    final hoje = somenteDia(DateTime.now());
    await Repositorio(banco).salvarInvestimento(
      InvestimentosCompanion(
        nome: const Value('CDB Banco X'),
        taxa: const Value(10000),
        aplicadoEm: Value(somarDias(hoje, -100)),
      ),
      aporteInicial: 100000,
    );
    await abrir(tester);

    // 1,0005 elevado a 100 dias.
    expect(find.textContaining('(+5,13%) · estimado'), findsOneWidget);
    await tester.ensureVisible(find.text('CDB Banco X'));
    await tester.tap(find.text('CDB Banco X'));
    await tester.pumpAndSettle();
    expect(find.text('Vale hoje (estimativa)'), findsOneWidget);
    expect(find.textContaining('do Banco Central até'), findsOneWidget);

    Future<void> resgatar({required bool tudo}) async {
      await tester.tap(find.text('Resgatar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        '1060',
      );
      if (tudo) await tester.tap(find.text('Resgatei tudo'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Resgatar'),
        ),
      );
      await tester.pumpAndSettle();
    }

    await resgatar(tudo: false);
    expect(find.textContaining('mais do que ele vale hoje'), findsOneWidget);
    await resgatar(tudo: true);
    expect(find.text('Resgatado'), findsOneWidget);
    expect(find.textContaining('(+6,00%)'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('conta nova abre em Boleto e a forma troca o campo', (
    tester,
  ) async {
    await abrir(tester);

    await abrirNova(tester, 'Conta a pagar');
    expect(find.text('Forma de pagamento'), findsOneWidget);
    expect(campo('Código de barras ou linha digitável'), findsOneWidget);
    expect(campo('Chave Pix ou Pix copia e cola'), findsNothing);

    await tester.tap(find.text('Forma de pagamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pix').last);
    await tester.pumpAndSettle();
    expect(campo('Chave Pix ou Pix copia e cola'), findsOneWidget);
    expect(campo('Código de barras ou linha digitável'), findsNothing);

    await fechar(tester);
  });

  testWidgets('preenche pelo código, envia e marca como repassada', (
    tester,
  ) async {
    final links = <Uri>[];
    await abrir(tester, links: links);

    await abrirNova(tester, 'Conta a pagar');
    await tester.enterText(campo('Conta'), 'Energia');
    await tester.enterText(
      campo('Código de barras ou linha digitável'),
      '846700000017 435900240209 024050002435 842210108119',
    );
    await tester.pumpAndSettle();

    expect(find.text('143,59'), findsOneWidget);

    await tester.tap(find.text('Toque para escolher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Enviar no WhatsApp'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2. Enviar só o código'));
    await tester.pumpAndSettle();

    expect(
      links.single.queryParameters['text'],
      '846700000017435900240209024050002435842210108119',
    );

    await tester.tap(find.text('Enviei'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Repassada'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('lança compra só minha no cartão e vê na fatura', (tester) async {
    await abrir(tester);
    final repositorio = Repositorio(banco);
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion.insert(
        nome: 'Nubank',
        fechamento: 5,
        vencimento: 12,
      ),
    );
    await tester.pumpAndSettle();

    await abrirNova(tester, 'Compra no cartão');
    await tester.enterText(campo('O que foi comprado'), 'Tênis');
    await tester.enterText(campo('Valor total'), '240,00');
    await tocarEm(tester, find.text('Salvar'));

    // Sem ninguém escolhido a compra é toda minha: não gera cobrança.
    expect(await banco.select(banco.cobrancas).get(), isEmpty);
    final parcela = (await banco.select(banco.parcelas).get()).single;
    expect(parcela.valor, 24000);
    final fatura = (await banco.select(banco.boletos).get()).single;
    expect(fatura.descricao, 'Fatura Nubank');
    expect(fatura.valorCentavos, 24000);

    await fechar(tester);
  });

  testWidgets('parcela uma compra, cobra o mês e envia a chave Pix', (
    tester,
  ) async {
    final links = <Uri>[];
    await abrir(tester, links: links);
    final repositorio = Repositorio(banco);
    await repositorio.salvarPessoa(nome: 'Ana', telefone: '85999990000');
    await repositorio.salvarChave(
      apelido: 'Principal',
      tipo: 'E-mail',
      chave: 'teste@exemplo.com',
      padrao: true,
    );

    Future<void> tocar(Finder alvo) async {
      await tester.ensureVisible(alvo);
      await tester.pumpAndSettle();
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    await tocar(find.text('Movimentos'));
    await abrirNova(tester, 'Compra no cartão');
    await tester.enterText(campo('O que foi comprado'), 'Geladeira');
    await tester.enterText(campo('Valor total'), '600,00');
    await tester.enterText(campo('Parcelas'), '6');
    await tocar(find.text('Toque para escolher'));
    await tocar(find.text('OK'));
    await tocar(find.text('Ana'));
    await tocar(find.text('Salvar'));

    expect(await banco.select(banco.cobrancas).get(), hasLength(6));
    expect(find.text('Geladeira (1/6)'), findsOneWidget);

    await tocar(find.byTooltip('Cobrar no WhatsApp').first);
    await tocar(find.text('1. Enviar cobrança'));
    await tocar(find.text('Enviei'));
    await tocar(find.text('2. Enviar só a chave Pix'));

    expect(links.first.path, '/5585999990000');
    expect(links.first.queryParameters['text'], contains('Geladeira (1/6)'));
    expect(
      links.first.queryParameters['text'],
      isNot(contains('Geladeira (2/6)')),
    );
    expect(links.last.queryParameters['text'], 'teste@exemplo.com');
    final enviadas = (await banco.select(banco.cobrancas).get()).where(
      (c) => c.enviadaEm != null,
    );
    expect(enviadas, hasLength(1));

    await fechar(tester);
  });

  testWidgets('filtra boletos e cobranças na tela de contas', (tester) async {
    await abrir(tester);
    final repositorio = Repositorio(banco);
    await repositorio.salvarPessoa(nome: 'Ana');
    final ana = (await banco.select(banco.pessoas).get()).last.id;
    await repositorio.salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Água',
        vencimento: DateTime(2030, 1, 10),
        quemArca: QuemArca.familia,
      ),
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Mercado',
        valorTotal: 5000,
        quantidade: 1,
        dataCompra: DateTime(2030),
        primeiroVencimento: DateTime(2030, 1, 5),
        partes: [Parte(pessoaId: ana, valor: 5000)],
      ),
    );
    await tester.tap(find.text('Movimentos'));
    await tester.pumpAndSettle();

    expect(find.text('Água'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'Filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Todos os meses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pronto'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'Filtros (1)'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Todos os meses'), findsOneWidget);
    expect(find.text('Água'), findsOneWidget);
    expect(find.text('Mercado'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'A pagar'));
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(InputChip, 'Todos os meses'),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'Filtros'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Todos os meses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pronto'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'A receber'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'A receber'));
    await tester.pumpAndSettle();
    expect(find.text('Água'), findsNothing);

    await tester.tap(find.byTooltip('Marcar como recebido'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Pagas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pagas'));
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsOneWidget);

    await fechar(tester);
  });

  testWidgets('segura uma conta, marca várias e envia no WhatsApp', (
    tester,
  ) async {
    final links = <Uri>[];
    await abrir(tester, links: links);
    final repositorio = Repositorio(banco);
    for (final nome in ['Água', 'Internet']) {
      await repositorio.salvarBoleto(
        BoletosCompanion.insert(
          descricao: nome,
          vencimento: DateTime(2030, 1, 10),
          valorCentavos: const Value(5000),
          quemArca: QuemArca.familia,
        ),
      );
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Movimentos'));
    await tester.pumpAndSettle();
    await tocarEm(tester, find.byTooltip('Buscar'));
    await tester.enterText(find.byType(TextField), '50,00');
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Água'));
    await tester.pumpAndSettle();
    expect(find.text('1 selecionada'), findsOneWidget);
    await tester.tap(find.text('Internet'));
    await tester.pumpAndSettle();
    expect(find.text('2 selecionadas'), findsOneWidget);

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    final texto = links.single.queryParameters['text'];
    expect(texto, contains('Água'));
    expect(texto, contains('Internet'));
    expect(texto, contains('Total:'));

    await tester.tap(find.text('Enviei'));
    await tester.pumpAndSettle();
    expect(find.text('2 selecionadas'), findsNothing);
    final boletos = await banco.select(banco.boletos).get();
    expect(boletos.every((b) => b.enviadoEm != null), isTrue);

    await fechar(tester);
  });

  testWidgets('seleciona no Início e em Movimentos, e o voltar desmarca', (
    tester,
  ) async {
    await abrir(tester);
    await Repositorio(banco).salvarBoleto(
      BoletosCompanion.insert(
        descricao: 'Água',
        vencimento: DateTime(2020, 1, 10),
        quemArca: QuemArca.familia,
      ),
    );
    await tester.pumpAndSettle();

    for (final aba in ['Início', 'Movimentos']) {
      await tester.tap(find.text(aba));
      await tester.pumpAndSettle();
      if (aba == 'Movimentos') {
        await tester.tap(
          find.byTooltip('Filtros').evaluate().isEmpty
              ? find.text('Filtros')
              : find.byTooltip('Filtros'),
        );
        await tester.pumpAndSettle();
        await tocarEm(tester, find.text('Todos os meses'));
        await tocarEm(tester, find.text('Pronto'));
      }
      await tester.longPress(find.text('Água'));
      await tester.pumpAndSettle();
      expect(find.text('1 selecionada'), findsOneWidget, reason: aba);

      // Com algo marcado, o botão "Pago" marca em vez de dar baixa.
      await tester.tap(find.text('Pago'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('1 selecionada'), findsNothing, reason: aba);
      expect((await banco.select(banco.boletos).get()).single.pagoEm, isNull);

      await tester.longPress(find.text('Água'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('1 selecionada'), findsNothing, reason: aba);
    }

    await fechar(tester);
  });

  testWidgets('não salva boleto sem nome e sem data', (tester) async {
    await abrir(tester);

    await abrirNova(tester, 'Conta a pagar');
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o nome da conta'), findsOneWidget);
    expect(find.text('Escolha a data'), findsOneWidget);
    expect(await banco.select(banco.boletos).get(), isEmpty);

    await fechar(tester);
  });
}
