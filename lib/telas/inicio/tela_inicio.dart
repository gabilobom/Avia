import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../ajustes/tela_ajustes.dart';
import '../../core/dinheiro.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/resumo.dart';
import '../../dominio/situacao.dart';
import '../boletos/item_boleto.dart';
import '../busca/tela_busca.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import '../comum/menu_da_conta.dart';
import 'alertas.dart';
import '../comum/seletor_de_mes.dart';
import '../contas/nova_conta.dart';

class TelaInicio extends ConsumerWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boletos = ref.watch(boletosProvider);
    final cobrancas = ref.watch(cobrancasProvider);
    final hoje = ref.watch(hojeProvider);
    final mes = ref.watch(mesProvider);
    final ehMesAtual = mes.year == hoje.year && mes.month == hoje.month;

    final AsyncValue<({bool vazio, Resumo resumo})> dados = switch ((
      boletos,
      cobrancas,
    )) {
      (AsyncData(value: final b), AsyncData(value: final c)) => AsyncData((
        vazio: b.isEmpty && c.isEmpty,
        resumo: montarResumo(boletos: b, cobrancas: c, hoje: hoje, mes: mes),
      )),
      (AsyncError(:final error, :final stackTrace), _) ||
      (
        _,
        AsyncError(:final error, :final stackTrace),
      ) => AsyncError<({bool vazio, Resumo resumo})>(error, stackTrace),
      _ => const AsyncLoading<({bool vazio, Resumo resumo})>(),
    };

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const LogoAvia(),
        actions: [
          IconButton(
            tooltip: 'Buscar',
            onPressed: () => abrirTela(context, const TelaBusca()),
            icon: const Icon(Icons.search),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'Tema',
            icon: const Icon(Icons.brightness_6),
            initialValue: ref.watch(modoDoTemaProvider),
            onSelected: ref.read(modoDoTemaProvider.notifier).escolher,
            itemBuilder: (_) => const [
              PopupMenuItem(value: ThemeMode.system, child: Text('Do celular')),
              PopupMenuItem(value: ThemeMode.light, child: Text('Claro')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Escuro')),
            ],
          ),
          IconButton(
            tooltip: 'Ajustes',
            onPressed: () => abrirTela(context, const TelaAjustes()),
            icon: const Icon(Icons.settings),
          ),
          const MenuDaConta(),
        ],
      ),
      floatingActionButton: const BotaoNovaConta(),
      body: Carregado(
        valor: dados,
        construir: (dados) {
          if (dados.vazio) return const Vazio('Nenhuma conta cadastrada.');
          final resumo = dados.resumo;
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumo',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
              const SeletorDeMes(),
              _Totais(resumo),
              const LembreteDeBackup(),
              if (ehMesAtual) const AlertasDoPainel(),
              if (!ehMesAtual)
                ..._doMes(
                  boletos.value ?? const [],
                  cobrancas.value ?? const [],
                  mes,
                )
              else ...[
                if (resumo.semPendencias)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Nada para resolver nos próximos dias.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ..._secao(context, 'Vencidas', resumo.vencidas),
                ..._secao(context, 'Vencem hoje', resumo.hoje),
                ..._secao(
                  context,
                  'Próximos $diasProximos dias',
                  resumo.proximas,
                ),
                if (resumo.semCodigo.isNotEmpty) ...[
                  _Titulo('Falta o código'),
                  for (final item in resumo.semCodigo) ItemBoleto(item),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _doMes(
    List<BoletoDetalhado> boletos,
    List<CobrancaDetalhada> cobrancas,
    DateTime mes,
  ) {
    bool doMes(DateTime data) =>
        data.year == mes.year && data.month == mes.month;
    final itens = [
      for (final b in boletos)
        if (doMes(b.boleto.vencimento)) (b.boleto.vencimento, ItemBoleto(b)),
      for (final c in cobrancas)
        if (doMes(c.cobranca.vencimento))
          (c.cobranca.vencimento, ItemCobranca(c) as Widget),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [
      _Titulo('Contas de ${nomeDoMes(mes)}'),
      if (itens.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('Nada neste mês.', textAlign: TextAlign.center),
        ),
      for (final item in itens) item.$2,
    ];
  }

  List<Widget> _secao(BuildContext context, String titulo, Pendencias grupo) =>
      grupo.vazia
      ? const []
      : [
          _Titulo(titulo),
          for (final item in grupo.boletos) ItemBoleto(item),
          for (final item in grupo.cobrancas) ItemCobranca(item),
        ];
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(texto, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _Totais extends StatelessWidget {
  const _Totais(this.resumo);

  final Resumo resumo;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final escuro = cores.brightness == Brightness.dark;
    final suave = cores.onPrimary.withValues(alpha: 0.1);
    final semValor = resumo.boletosSemValor;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cores.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        spacing: 12,
        children: [
          _Total(
            rotulo: 'A pagar no mês',
            valor: formatarCentavos(resumo.totalDoMes),
            nota: semValor == 0 ? null : '$semValor sem valor informado',
            fundo: suave,
            cor: cores.onPrimary,
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: _Total(
                    rotulo: 'A receber no mês',
                    valor: formatarCentavos(resumo.aReceberNoMes),
                    fundo: cores.tertiary,
                    cor: cores.onTertiary,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _Total(
                    rotulo: 'Em atraso',
                    valor: '${resumo.atrasadas}',
                    fundo: suave,
                    cor: cores.onPrimary,
                    corDoValor: escuro ? cores.onPrimary : ouro,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.rotulo,
    required this.valor,
    required this.fundo,
    required this.cor,
    this.corDoValor,
    this.nota,
  });

  final String rotulo;
  final String valor;
  final String? nota;
  final Color fundo;
  final Color cor;
  final Color? corDoValor;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: textos.bodyMedium?.copyWith(color: cor)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              style: textos.headlineMedium?.copyWith(color: corDoValor ?? cor),
            ),
          ),
          if (nota != null)
            Text(nota!, style: textos.bodySmall?.copyWith(color: cor)),
        ],
      ),
    );
  }
}
