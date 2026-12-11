import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../ajustes/tela_ajustes.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../app/financas.dart';
import '../../dominio/financeiro.dart';
import '../../dominio/resumo.dart';
import '../../dominio/situacao.dart';
import '../boletos/item_boleto.dart';
import '../busca/tela_busca.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import '../comum/menu_da_conta.dart';
import 'alertas.dart';
import 'meios_do_inicio.dart';
import '../../dados/banco.dart';
import '../comum/seletor_de_mes.dart';

const versaoDoApp = '3.4.0';

class TelaInicio extends ConsumerWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoaFiltro = ref.watch(pessoaDoInicioProvider);
    final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
    final cartoesTodos =
        ref.watch(cartoesProvider).value ?? const <CartaoDeCredito>[];
    final boletos = ref
        .watch(boletosProvider)
        .whenData(
          (lista) =>
              boletosDaPessoa(lista, cartoesTodos, pessoas, pessoaFiltro),
        );
    final cobrancas = ref
        .watch(cobrancasProvider)
        .whenData((lista) => cobrancasDaPessoa(lista, pessoaFiltro));
    final entradas = ref.watch(entradasProvider).value ?? const [];
    final compartilhadas =
        ref.watch(parcelasRecebidasProvider).value ?? const [];
    final hoje = ref.watch(hojeProvider);
    final mes = ref.watch(mesProvider);
    final ehMesAtual = mes.year == hoje.year && mes.month == hoje.month;
    // O saldo é sempre o meu: com o filtro em outra pessoa não faz sentido,
    // porque o app não sabe quanto ela recebe.
    final euFiltrado =
        pessoaFiltro == null ||
        pessoas.any((p) => p.id == pessoaFiltro && p.ehEu);
    final financeiro = ref.watch(dadosFinanceirosProvider);
    final saldo = !euFiltrado || financeiro == null
        ? null
        : financasDoMes(financeiro, mes).saldoPrevisto;

    final AsyncValue<({bool vazio, Resumo resumo})> dados = switch ((
      boletos,
      cobrancas,
    )) {
      (AsyncData(value: final b), AsyncData(value: final c)) => AsyncData((
        vazio:
            pessoaFiltro == null &&
            b.isEmpty &&
            c.isEmpty &&
            compartilhadas.isEmpty,
        resumo: montarResumo(
          boletos: b,
          cobrancas: c,
          hoje: hoje,
          mes: mes,
          entradas: entradas,
          compartilhadas: compartilhadas,
        ),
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
          const BotaoDeVisibilidade(),
          IconButton(
            tooltip: 'Buscar',
            onPressed: () => abrirTela(context, const TelaBusca()),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Ajustes',
            onPressed: () => abrirTela(context, const TelaAjustes()),
            icon: const Icon(Icons.settings),
          ),
          const MenuDaConta(),
        ],
      ),
      body: Carregado(
        valor: dados,
        construir: (dados) {
          if (dados.vazio) {
            return Column(
              children: [
                const FiltroDePessoasDoInicio(),
                MeiosDoInicio(mes: mes),
                const Expanded(child: Vazio('Nenhuma conta cadastrada.')),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Avia! v$versaoDoApp',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            );
          }
          final resumo = dados.resumo;
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              const SeletorDeMes(),
              const FiltroDePessoasDoInicio(),
              _Totais(resumo, saldo: saldo),
              MeiosDoInicio(mes: mes),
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
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'Avia! v$versaoDoApp',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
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
  const _Totais(this.resumo, {this.saldo});

  final Resumo resumo;

  /// O que sobra das entradas do mês depois do que sai do meu dinheiro.
  /// Nulo quando o filtro está em outra pessoa.
  final int? saldo;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final escuro = cores.brightness == Brightness.dark;
    final suave = cores.onPrimary.withValues(alpha: 0.1);
    final semValor = resumo.boletosSemValor;
    final saldo = this.saldo;
    final textoSaldo = saldo == null
        ? ''
        : saldo >= 0
        ? '+${mostrarCentavos(saldo)}'
        : '-${mostrarCentavos(-saldo)}';
    final negativo = (saldo ?? 0) < 0;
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
            rotulo: 'A receber no mês',
            valor: mostrarCentavos(resumo.aReceberNoMes),
            nota: resumo.entradasNoMes == 0
                ? null
                : 'Inclui ${mostrarCentavos(resumo.entradasNoMes)} '
                      'de salário e entradas',
            fundo: cores.tertiary,
            cor: cores.onTertiary,
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: _Total(
                    rotulo: 'A pagar no mês',
                    valor: mostrarCentavos(resumo.totalDoMes),
                    nota: semValor == 0
                        ? null
                        : '$semValor sem valor informado',
                    fundo: suave,
                    cor: cores.onPrimary,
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
          if (saldo != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: suave,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Icon(
                        negativo ? Icons.trending_down : Icons.trending_up,
                        size: 18,
                        color: negativo
                            ? (escuro ? cores.error : ouro)
                            : cores.onPrimary,
                      ),
                      Text(
                        'Sobra do mês',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: cores.onPrimary),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          textoSaldo,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: negativo
                                    ? (escuro ? cores.error : ouro)
                                    : cores.onPrimary,
                              ),
                        ),
                      ),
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
