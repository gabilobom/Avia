import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../telas/inicio/tela_inicio.dart';
import '../servicos/compartilhados.dart';
import '../telas/cobrancas/formulario_compra.dart';
import '../telas/contas/nova_conta.dart';
import '../telas/pessoas/tela_pessoas_e_grupos.dart';
import '../telas/bloqueio/guarda_de_bloqueio.dart';
import '../telas/boletos/formulario_boleto.dart';
import '../telas/boletos/pagar_agora.dart';
import '../telas/importar/abrir_recebido.dart';
import '../telas/avisos/adiar_aviso.dart';
import '../telas/comum/campo_conta.dart';
import '../telas/comum/componentes.dart';
import '../telas/comum/larguras.dart';
import '../telas/contas/tela_contas.dart';
import '../telas/entrar/tela_entrar.dart';
import '../telas/entrar/tela_sem_convite.dart';
import '../servicos/convites.dart';
import '../telas/financas/tela_financas.dart';
import 'envios.dart';
import 'extras.dart';
import 'indices.dart';
import 'provedores.dart';
import 'rotina.dart';
import 'tema.dart';

class AviaApp extends ConsumerWidget {
  const AviaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Avia!',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: temaAvia(Brightness.light, _semente(ref.watch(corDoTemaProvider))),
      darkTheme: temaAvia(
        Brightness.dark,
        _semente(ref.watch(corDoTemaProvider)),
      ),
      themeMode: ref.watch(modoDoTemaProvider),
      // No computador, arrastar com o mouse também troca de página e rola.
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      builder: (context, child) {
        final app = GuardaDeBloqueio(child: child!);
        final sobra = MediaQuery.sizeOf(context).width - 480;
        return telaLarga(context)
            ? AvisosFlutuantes(margem: sobra / 2, child: app)
            : app;
      },
      home: const Entrada(),
    );
  }
}

void _registrar(Object erro) => debugPrint('Falha na rotina: $erro');

class Entrada extends ConsumerWidget {
  const Entrada({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessaoProvider, (_, sessao) {
      if (sessao.hasValue && sessao.value == null) {
        unawaited(ref.read(avisosProvider).cancelar().catchError(_registrar));
        Navigator.of(context).popUntil((rota) => rota.isFirst);
      }
    });
    return ref
        .watch(sessaoProvider)
        .when(
          data: (sessao) => sessao == null
              ? const TelaEntrar()
              : ref
                    .watch(acessoProvider)
                    .when(
                      data: (acesso) => acesso == Acesso.semConvite
                          ? const TelaSemConvite()
                          : Principal(key: ValueKey(sessao.usuario.id)),
                      loading: () => const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) => const TelaSemConvite(falhou: true),
                    ),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Scaffold(
            body: Vazio('Não foi possível verificar sua conta. Abra de novo.'),
          ),
        );
  }
}

class Principal extends ConsumerStatefulWidget {
  const Principal({super.key});

  @override
  ConsumerState<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends ConsumerState<Principal> {
  late final AppLifecycleListener _cicloDeVida;
  int _aba = 0;
  // Mantém a aba como está quando a janela muda de tamanho.
  final _conteudo = GlobalKey();
  StreamSubscription<ItemRecebido>? _recebidos;
  StreamSubscription<String>? _acoes;
  StreamSubscription<void>? _gastos;
  bool _gastoAberto = false;
  bool _enviandoAoDrive = false;
  bool _publicando = false;
  bool _publicarDeNovo = false;
  bool _teveLancamentos = false;
  Timer? _relogioDaNuvem;

  @override
  void initState() {
    super.initState();
    _cicloDeVida = AppLifecycleListener(
      onResume: () {
        ref.read(hojeProvider.notifier).atualizar();
        ref.invalidate(planoDeAvisosProvider);
        ref.invalidate(indicesProvider);
        _gerarRecorrencias();
        _limparAnexos();
        unawaited(_backupAutomatico());
        _enviarParaNuvem();
        _ligarRecebimento();
      },
    );
    ref.listenManual(hojeProvider, (_, _) => _gerarRecorrencias());
    ref.listenManual(
      parcelasProvider.select(
        (valor) => valor.value
            ?.map(
              (p) =>
                  '${p.parcela.id}:${p.parcela.valor}:'
                  '${p.parcela.competencia}:${p.compra.cartaoId}',
            )
            .join(','),
      ),
      (antes, depois) {
        if (antes != null && antes != depois) _gerarRecorrencias();
      },
    );
    unawaited(
      migrarCartaoAntigo(ref.read(repositorioProvider))
          .then((_) => _gerarRecorrencias())
          .catchError(_registrar),
    );
    ref.listenManual(planoDeAvisosProvider, (_, plano) {
      if (plano == null) return;
      unawaited(
        ref.read(avisosProvider).reagendar(plano).catchError(_registrar),
      );
    }, fireImmediately: true);
    _gerarRecorrencias();
    _limparAnexos();
    unawaited(_pedirPermissao());
    _enviarParaNuvem();
    _ligarRecebimento();
    _relogioDaNuvem = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _enviarParaNuvem(),
    );
    _recebidos = ref.read(compartilhadosProvider).receber().listen((item) {
      if (mounted) unawaited(abrirRecebido(context, ref, item));
    }, onError: (Object erro) => _registrar(erro));
    unawaited(_backupAutomatico());
    _acoes = ref
        .read(avisosProvider)
        .acoes
        .listen(
          (item) => unawaited(_quitarPeloAviso(item)),
          onError: (Object erro) => _registrar(erro),
        );
    _gastos = ref
        .read(widgetDaTelaProvider)
        .pedidosDeGasto
        .listen(
          (_) => unawaited(_abrirGasto().catchError(_registrar)),
          onError: (Object erro) => _registrar(erro),
        );
    ref.listenManual(resumoDaTelaProvider, (_, resumo) {
      if (resumo == null) return;
      unawaited(
        ref.read(widgetDaTelaProvider).atualizar(resumo).catchError(_registrar),
      );
    }, fireImmediately: true);
    ref.listenManual(cobrancasProvider, (_, _) => _publicarCompartilhadas());
    ref.listenManual(boletosProvider, (_, _) => _publicarCompartilhadas());
    _publicarCompartilhadas();
  }

  /// Manda a cada pessoa o que ela tem para pagar. Um envio por vez: se algo
  /// muda no meio, vai outro logo depois com a lista nova.
  Future<void> _publicarCompartilhadas() =>
      ref.read(enviosProvider).enviar(_publicarAgora);

  Future<void> _publicarAgora() async {
    _publicarDeNovo = true;
    if (_publicando) return;
    _publicando = true;
    try {
      while (_publicarDeNovo && mounted && !ref.read(enviosProvider).parados) {
        _publicarDeNovo = false;
        final cobrancas = ref.read(cobrancasProvider).value;
        final boletos = ref.read(boletosProvider).value;
        if (cobrancas == null || boletos == null) return;
        // Aparelho novo, antes de baixar da nuvem: publicar a lista vazia
        // apagaria o que os outros já receberam.
        if (cobrancas.isNotEmpty || boletos.isNotEmpty) _teveLancamentos = true;
        if (!_teveLancamentos) return;
        final usuario = ref.read(sessaoProvider).value?.usuario;
        final email = usuario?.email;
        if (usuario == null || email == null || email.trim().isEmpty) return;
        final chaves = ref.read(chavesPixProvider).value ?? const [];
        await ref
            .read(canalCompartilhadoProvider)
            .publicar(
              credorId: usuario.id,
              credorNome: usuario.nome ?? email,
              credorEmail: email,
              cobrancas: cobrancas,
              boletos: boletos,
              credorPix: chaves
                  .where((c) => c.padrao)
                  .map((c) => c.chave)
                  .firstOrNull,
            );
      }
    } catch (erro) {
      _registrar(erro);
    } finally {
      _publicando = false;
    }
  }

  /// "+ Gasto" do widget. Tocar de novo com o formulário aberto não empilha
  /// outro por cima do que já está sendo preenchido.
  Future<void> _abrirGasto() async {
    if (_gastoAberto) return;
    _gastoAberto = true;
    try {
      // O formulário já escolhe o cartão quando só existe um; com o app
      // abrindo agora, a lista ainda não carregou.
      await ref.read(cartoesProvider.future);
      if (!mounted) return;
      await abrirTela(context, const FormularioCompra());
    } finally {
      _gastoAberto = false;
    }
  }

  Future<void> _copiarPixDoAviso(String item) async {
    final id = int.tryParse(item.split(':').last);
    final boletos = await ref.read(boletosProvider.future);
    final boleto = boletos.where((b) => b.boleto.id == id).firstOrNull;
    final chave = boleto?.boleto.chavePix;
    if (boleto == null || chave == null || !mounted) return;
    final mensageiro = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: chave));
    if (!mounted) return;
    abrirTela(context, FormularioBoleto(item: boleto));
    mensageiro.showSnackBar(
      SnackBar(
        content: Text(
          'Pix de ${boleto.boleto.descricao} copiado. '
          'Cole no app do banco.',
        ),
      ),
    );
  }

  /// "Adiar" no aviso: pergunta por quanto tempo e agenda o lembrete de novo.
  Future<void> _adiarPeloAviso(String item) async {
    final config = await ref.read(configAvisosProvider.future);
    final agora = ref.read(agoraProvider)();
    if (!mounted) return;
    final quando = await escolherAdiamento(
      context,
      agora: agora,
      config: config,
    );
    if (quando == null) return;
    await ref.read(avisosAdiadosProvider.notifier).adiar(item, quando, agora);
    if (!mounted) return;
    final hora =
        '${quando.hour.toString().padLeft(2, '0')}:'
        '${quando.minute.toString().padLeft(2, '0')}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          quando.day == agora.day
              ? 'Aviso adiado para $hora'
              : 'Aviso adiado para amanhã, $hora',
        ),
      ),
    );
  }

  Future<void> _quitarPeloAviso(String item) async {
    if (item.startsWith('adiar:')) return _adiarPeloAviso(item.substring(6));
    if (item.startsWith('pix:')) return _copiarPixDoAviso(item.substring(4));
    final partes = item.split(':');
    final id = partes.length == 2 ? int.tryParse(partes[1]) : null;
    if (id == null) return;
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    final mensageiro = ScaffoldMessenger.of(context);
    final String mensagem;
    final Future<void> Function() desfazer;
    if (partes[0] == 'boleto') {
      final boletos = await ref.read(boletosProvider.future);
      final boleto = boletos.where((b) => b.boleto.id == id).firstOrNull;
      if (boleto == null || boleto.boleto.pagoEm != null) return;
      if (!mounted) return;
      if (!await marcarComoPago(context, ref, boleto.boleto)) return;
      mensagem = '${boleto.boleto.descricao} marcado como pago';
      desfazer = () => repositorio.definirPagamento(id, null);
    } else {
      final cobrancas = await ref.read(cobrancasProvider.future);
      final cobranca = cobrancas.where((c) => c.cobranca.id == id).firstOrNull;
      if (cobranca == null || cobranca.saldo == 0) return;
      final contas = await ref.read(contasBancariasProvider.future);
      await repositorio.receberSaldo(
        id,
        hoje,
        contaId: contaProvavel(contas, preferida: cobranca.compra.contaId),
      );
      mensagem = '${cobranca.titulo} marcado como recebido';
      desfazer = () => repositorio.desfazerRecebimentos(id);
    }
    if (!mounted) return;
    avisarComDesfazer(mensageiro, mensagem, () => unawaited(desfazer()));
  }

  Future<void> _backupAutomatico() async {
    if (_enviandoAoDrive || ref.read(enviosProvider).parados) return;
    _enviandoAoDrive = true;
    try {
      if (!await ref.read(driveAutomaticoProvider.future)) return;
      final ultimo = await ref.read(ultimoBackupProvider.future);
      if (!mounted) return;
      if (ultimo != null &&
          ref.read(agoraProvider)().difference(ultimo) <
              const Duration(days: 1)) {
        return;
      }
      await enviarBackupAoDrive(ref, podePerguntar: false);
    } on Exception catch (erro) {
      _registrar(erro);
    } finally {
      _enviandoAoDrive = false;
    }
  }

  void _gerarRecorrencias() {
    unawaited(
      ref
          .read(repositorioProvider)
          .gerarRecorrencias(ref.read(hojeProvider))
          .catchError(_registrar),
    );
  }

  void _ligarRecebimento() {
    Future<void> ligar() async {
      if (!await ref.read(nuvemAtivaProvider.future)) return;
      await ref.read(nuvemAoVivoProvider).ligar();
    }

    unawaited(ligar().catchError(_registrar));
  }

  void _enviarParaNuvem() {
    Future<void> enviar() async {
      if (!await ref.read(nuvemAtivaProvider.future)) return;
      await ref.read(envioParaNuvemProvider.notifier).enviar();
    }

    unawaited(enviar().catchError(_registrar));
  }

  void _limparAnexos() {
    Future<void> limpar() async {
      if (!await ref.read(limparAnexosProvider.future)) return;
      await ref
          .read(repositorioProvider)
          .limparAnexosAntigos(ref.read(hojeProvider));
    }

    unawaited(limpar().catchError(_registrar));
  }

  Future<void> _pedirPermissao() async {
    try {
      final config = await ref.read(configAvisosProvider.future);
      if (!mounted || !config.ativos) return;
      await ref.read(avisosProvider).pedirPermissao();
    } on Exception catch (erro) {
      _registrar(erro);
    }
  }

  @override
  void dispose() {
    _cicloDeVida.dispose();
    _relogioDaNuvem?.cancel();
    unawaited(_recebidos?.cancel());
    unawaited(_acoes?.cancel());
    unawaited(_gastos?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conteudo = KeyedSubtree(
      key: _conteudo,
      child: switch (_aba) {
        0 => const TelaInicio(),
        1 => const TelaContas(),
        2 => const TelaFinancas(),
        _ => const TelaPessoasEGrupos(),
      },
    );
    if (telaLarga(context)) {
      final escondido = ref.watch(menuEscondidoProvider).value ?? false;
      void esconder(bool valor) =>
          unawaited(ref.read(menuEscondidoProvider.notifier).definir(valor));
      // Sem o menu sobra espaço: as telas de duas colunas crescem com ele.
      final maxima = escondido ? 1600.0 : 1280.0;
      return Scaffold(
        body: Row(
          children: [
            if (escondido)
              _MenuRecolhido(
                aoMostrar: () => esconder(false),
                aoAdicionar: () => abrirNovaConta(context),
              )
            else
              _MenuLateral(
                aoEsconder: () => esconder(true),
                aba: _aba,
                aoEscolher: (aba) => setState(() => _aba = aba),
                aoAdicionar: () => abrirNovaConta(context),
              ),
            Expanded(
              child: LarguraMaxima(
                // Início e Finanças usam duas colunas; listas ficam mais
                // estreitas, para o olho não atravessar a tela.
                _aba == 0 || _aba == 2 ? maxima : 1040,
                child: conteudo,
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: conteudo,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba < 2 ? _aba : _aba + 1,
        onDestinationSelected: (destino) {
          if (destino == 2) {
            abrirNovaConta(context);
            return;
          }
          setState(() => _aba = destino < 2 ? destino : destino - 1);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            label: 'Movimentos',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle, size: 36),
            label: 'Adicionar',
          ),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Finanças'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Pessoas'),
        ],
      ),
    );
  }
}

/// O que fica no lugar do menu escondido: uma tira com o botão para trazê-lo
/// de volta e o de adicionar.
class _MenuRecolhido extends StatelessWidget {
  const _MenuRecolhido({required this.aoMostrar, required this.aoAdicionar});

  final VoidCallback aoMostrar;
  final VoidCallback aoAdicionar;

  @override
  Widget build(BuildContext context) => SafeArea(
    right: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 0, 16),
      child: Column(
        spacing: 12,
        children: [
          IconButton(
            tooltip: 'Mostrar o menu',
            onPressed: aoMostrar,
            icon: const Icon(Icons.menu),
          ),
          IconButton.filled(
            tooltip: 'Adicionar',
            onPressed: aoAdicionar,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    ),
  );
}

class _MenuLateral extends StatelessWidget {
  const _MenuLateral({
    required this.aba,
    required this.aoEscolher,
    required this.aoAdicionar,
    required this.aoEsconder,
  });

  final VoidCallback aoEsconder;
  final int aba;
  final ValueChanged<int> aoEscolher;
  final VoidCallback aoAdicionar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final aberto = MediaQuery.sizeOf(context).width >= larguraDeNotebook;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cores.surfaceContainer,
        border: Border(right: BorderSide(color: cores.outlineVariant)),
      ),
      child: NavigationRail(
        backgroundColor: Colors.transparent,
        extended: aberto,
        minWidth: 96,
        minExtendedWidth: 224,
        labelType: aberto ? null : NavigationRailLabelType.all,
        selectedIndex: aba,
        onDestinationSelected: aoEscolher,
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            spacing: 16,
            children: [
              IconButton(
                tooltip: 'Esconder o menu',
                onPressed: aoEsconder,
                icon: const Icon(Icons.menu_open),
              ),
              LogoAvia(altura: aberto ? 48 : 32),
              if (aberto)
                SizedBox(
                  width: 192,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: aoAdicionar,
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar'),
                  ),
                )
              else
                IconButton.filled(
                  tooltip: 'Adicionar',
                  iconSize: 28,
                  onPressed: aoAdicionar,
                  icon: const Icon(Icons.add),
                ),
            ],
          ),
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.home),
            label: Text('Início'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.receipt_long),
            label: Text('Movimentos'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.bar_chart),
            label: Text('Finanças'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.people),
            label: Text('Pessoas'),
          ),
        ],
      ),
    );
  }
}

Color? _semente(int? cor) => cor == null ? null : Color(cor);
