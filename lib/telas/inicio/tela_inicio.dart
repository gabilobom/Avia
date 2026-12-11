import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/resumo.dart';
import '../../dominio/situacao.dart';
import '../ajustes/lembrete_de_backup.dart';
import '../boletos/item_boleto.dart';
import '../busca/tela_busca.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import '../comum/menu_da_conta.dart';
import 'alertas.dart';
import 'detalhes_dos_totais.dart';
import 'meios_do_inicio.dart';
import 'resumo_do_inicio.dart';
import '../comum/seletor_de_mes.dart';

const versaoDoApp = '3.4.0';

class TelaInicio extends ConsumerWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoje = ref.watch(hojeProvider);
    final mes = ref.watch(mesProvider);
    final ehMesAtual = mes.year == hoje.year && mes.month == hoje.month;
    // O saldo é sempre o meu: com o filtro em outra pessoa não faz sentido,
    // porque o app não sabe quanto ela recebe.
    final saldo = ref.watch(financasDoInicioProvider)?.saldoPrevisto;
    final dados = ref.watch(resumoDoInicioProvider);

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
          final doMes = ehMesAtual
              ? const <Widget>[]
              : _doMes(dados.boletos, dados.cobrancas, mes);
          final semNada = ehMesAtual ? resumo.semPendencias : doMes.isEmpty;
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              const SeletorDeMes(),
              const FiltroDePessoasDoInicio(),
              _Totais(resumo, saldo: saldo),
              const LembreteDeBackup(),
              if (ehMesAtual) const AlertasDoPainel(),
              if (!ehMesAtual) ...[
                TituloDeSecao('Contas de ${nomeDoMes(mes)}'),
                if (doMes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Nada neste mês.', textAlign: TextAlign.center),
                  ),
                ...doMes,
              ] else ...[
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
                  TituloDeSecao('Falta o código'),
                  for (final item in resumo.semCodigo) ItemBoleto(item),
                ],
              ],
              MeiosRecolhidos(mes: mes, inicialmenteAberto: semNada),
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

  /// As contas e cobranças de um mês que não é o atual, em ordem de
  /// vencimento. Só os itens: o título fica com quem chama, para dar para
  /// saber se o mês está vazio.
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
    return [for (final item in itens) item.$2];
  }

  List<Widget> _secao(BuildContext context, String titulo, Pendencias grupo) =>
      grupo.vazia
      ? const []
      : [
          TituloDeSecao(titulo),
          for (final item in grupo.boletos) ItemBoleto(item),
          for (final item in grupo.cobrancas) ItemCobranca(item),
        ];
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
        borderRadius: BorderRadius.circular(raioGrande),
      ),
      child: Column(
        spacing: 12,
        children: [
          _Total(
            aoToque: () => abrirTela(context, const TelaAReceberDoMes()),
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
                    aoToque: () => abrirTela(context, const TelaAPagarDoMes()),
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
                    // Em atraso chama atenção pelo fundo, não por uma cor de
                    // letra fixa: assim segue a paleta escolhida e continua
                    // legível no claro e no escuro.
                    fundoDeAlerta: resumo.atrasadas > 0,
                    // Com a unidade: ao lado de dois valores em reais, um
                    // "2" sozinho lê como R$ 2.
                    valor: switch (resumo.atrasadas) {
                      0 => 'Nenhuma',
                      1 => '1 conta',
                      final n => '$n contas',
                    },
                    fundo: suave,
                    cor: cores.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (saldo != null)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: negativo ? cores.errorContainer : suave,
                borderRadius: BorderRadius.circular(raioCartao),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => abrirTela(context, const TelaSobraDoMes()),
                borderRadius: BorderRadius.circular(raioCartao),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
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
                                ? cores.onErrorContainer
                                : cores.onPrimary,
                          ),
                          Text(
                            'Sobra do mês',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: negativo
                                      ? cores.onErrorContainer
                                      : cores.onPrimary,
                                ),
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
                                        ? cores.onErrorContainer
                                        : cores.onPrimary,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: cores.onPrimary,
                      ),
                    ],
                  ),
                ),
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
    this.nota,
    this.aoToque,
    this.fundoDeAlerta = false,
  });

  final String rotulo;
  final String valor;
  final String? nota;
  final Color fundo;
  final Color cor;

  /// Troca o fundo pelo da cor de erro do tema, para o número pedir o olho
  /// sem depender de uma cor de letra fixa.
  final bool fundoDeAlerta;

  /// Abre a tela com os itens que formaram o número. Nulo quando não há
  /// detalhe a mostrar.
  final VoidCallback? aoToque;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final textos = tema.textTheme;
    final cor = fundoDeAlerta ? tema.colorScheme.onErrorContainer : this.cor;
    final fundo = fundoDeAlerta ? tema.colorScheme.errorContainer : this.fundo;
    final conteudo = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 4,
            children: [
              Expanded(
                child: Text(
                  rotulo,
                  style: textos.bodyMedium?.copyWith(color: cor),
                ),
              ),
              if (aoToque != null)
                Icon(Icons.chevron_right, size: 18, color: cor),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              style: textos.headlineMedium?.copyWith(color: cor),
            ),
          ),
          if (nota != null)
            Text(nota!, style: textos.bodySmall?.copyWith(color: cor)),
        ],
      ),
    );
    final forma = BorderRadius.circular(raioCartao);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: fundo, borderRadius: forma),
      clipBehavior: Clip.antiAlias,
      child: aoToque == null
          ? conteudo
          : InkWell(
              onTap: aoToque,
              borderRadius: forma,
              child: Semantics(button: true, child: conteudo),
            ),
    );
  }
}
