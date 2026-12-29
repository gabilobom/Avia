import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/resumo.dart';
import '../../dominio/situacao.dart';
import '../ajustes/lembrete_de_backup.dart';
import '../boletos/item_boleto.dart';
import '../busca/tela_busca.dart';
import '../calendario/tela_calendario.dart';
import '../cobrancas/item_cobranca.dart';
import '../../servicos/parcelas_compartilhadas.dart';
import '../comum/componentes.dart';
import '../contas/item_compartilhada.dart';
import '../comum/larguras.dart';
import '../comum/menu_da_conta.dart';
import '../comum/selecao.dart';
import 'alertas.dart';
import 'detalhes_dos_totais.dart';
import 'meios_do_inicio.dart';
import 'resumo_do_inicio.dart';
import '../comum/seletor_de_mes.dart';

const versaoDoApp = '3.5.0';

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
    final calendario = ref.watch(calendarioNoInicioProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        // Com o menu lateral a logo já está lá.
        title: telaLarga(context) ? const Text('Início') : const LogoAvia(),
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
      body: AreaDeSelecao(
        child: Carregado(
          valor: dados,
          construir: (dados) {
            if (dados.vazio) {
              return ListView(
                children: [
                  const FiltroDePessoasDoInicio(),
                  MeiosDoInicio(mes: mes),
                  const Vazio('Nenhuma conta cadastrada.'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Avia! v$versaoDoApp',
                      textAlign: TextAlign.center,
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
                : _doMes(
                    dados.boletos,
                    dados.cobrancas,
                    dados.compartilhadas,
                    mes,
                  );
            // O mês e a pessoa ficam fora das páginas: valem para as duas.
            return Column(
              children: [
                if (telaLarga(context) &&
                    MediaQuery.sizeOf(context).width >= larguraDeNotebook)
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 368, child: SeletorDeMes()),
                      Expanded(child: FiltroDePessoasDoInicio()),
                    ],
                  )
                else ...const [SeletorDeMes(), FiltroDePessoasDoInicio()],
                Expanded(
                  child: _Paginas(
                    meios: ListView(
                      primary: false,
                      padding: const EdgeInsets.only(bottom: 96),
                      children: [MeiosDoInicio(mes: mes)],
                    ),
                    painel: ListView(
                      padding: const EdgeInsets.only(bottom: 96),
                      children: [
                        _Totais(resumo, saldo: saldo),
                        const LembreteDeBackup(),
                        if (ehMesAtual) const AlertasDoPainel(),
                        const _ListaOuCalendario(),
                        if (calendario)
                          CalendarioDoMes.embutido(
                            boletos: dados.boletos,
                            cobrancas: dados.cobrancas,
                            compartilhadas: dados.compartilhadas,
                          )
                        else if (!ehMesAtual) ...[
                          TituloDeSecao('Contas de ${nomeDoMes(mes)}'),
                          if (doMes.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'Nada neste mês.',
                                textAlign: TextAlign.center,
                              ),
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
                            for (final item in resumo.semCodigo)
                              ItemBoleto(item),
                          ],
                        ],
                        const SizedBox(height: 24),
                        Center(
                          child: Text(
                            'Avia! v$versaoDoApp',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// As contas e cobranças de um mês que não é o atual, em ordem de
  /// vencimento. Só os itens: o título fica com quem chama, para dar para
  /// saber se o mês está vazio.
  List<Widget> _doMes(
    List<BoletoDetalhado> boletos,
    List<CobrancaDetalhada> cobrancas,
    List<ParcelaCompartilhada> compartilhadas,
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
      for (final c in compartilhadas)
        if (doMes(c.vencimento)) (c.vencimento, ItemCompartilhada(c)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final item in itens) item.$2];
  }

  List<Widget> _secao(BuildContext context, String titulo, Pendencias grupo) =>
      grupo.vazia
      ? const []
      : [
          TituloDeSecao(titulo),
          for (final item in grupo.boletos) ItemBoleto(item),
          for (final item in grupo.compartilhadas) ItemCompartilhada(item),
          for (final item in grupo.cobrancas) ItemCobranca(item),
        ];
}

/// Troca a lista de contas pelo calendário do mês. A escolha fica guardada.
class _ListaOuCalendario extends ConsumerWidget {
  const _ListaOuCalendario();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: false,
            icon: Icon(Icons.view_list),
            label: Text('Lista'),
          ),
          ButtonSegment(
            value: true,
            icon: Icon(Icons.calendar_view_month),
            label: Text('Calendário'),
          ),
        ],
        selected: {ref.watch(calendarioNoInicioProvider).value ?? false},
        onSelectionChanged: (escolha) => ref
            .read(calendarioNoInicioProvider.notifier)
            .definir(escolha.single),
      ),
    ),
  );
}

/// O Início em duas páginas que se trocam deslizando: o painel do mês e os
/// cartões e contas. Antes os meios ficavam num bloco recolhido no fim da
/// lista, que era preciso rolar até o fim para achar.
class _Paginas extends StatefulWidget {
  const _Paginas({required this.painel, required this.meios});

  final Widget painel;
  final Widget meios;

  @override
  State<_Paginas> createState() => _PaginasState();
}

/// Menor que a das outras telas: num tablet em pé já cabem o painel e uma
/// coluna de cartões, e esconder os cartões num deslize não ajuda ninguém.
const _larguraDasDuasPaginas = 600.0;

class _PaginasState extends State<_Paginas> {
  // Sempre abre no painel: os cartões e contas ficam a um deslize.
  final _controle = PageController();
  int _pagina = 0;

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  void _ir(int pagina) => _controle.animateToPage(
    pagina,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    const nomes = ['Painel do mês', 'Cartões, contas e investimentos'];
    return LayoutBuilder(
      builder: (context, limites) => limites.maxWidth >= _larguraDasDuasPaginas
          // Cabem as duas: nada fica escondido atrás de um deslize.
          ? Row(
              children: [
                Expanded(flex: 8, child: widget.painel),
                Expanded(flex: 5, child: widget.meios),
              ],
            )
          : _deslizando(cores, nomes),
    );
  }

  Widget _deslizando(ColorScheme cores, List<String> nomes) {
    return Column(
      children: [
        Expanded(
          child: PageView(
            controller: _controle,
            onPageChanged: (pagina) => setState(() => _pagina = pagina),
            children: [widget.painel, widget.meios],
          ),
        ),
        // As bolinhas dizem que há outra página: sem elas o deslizar fica
        // escondido. Tocar também muda, para quem não descobre o gesto.
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < nomes.length; i++)
                Semantics(
                  button: true,
                  selected: _pagina == i,
                  label: nomes[i],
                  child: InkResponse(
                    onTap: () => _ir(i),
                    radius: 16,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Container(
                        width: _pagina == i ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _pagina == i
                              ? cores.primary
                              : cores.onSurfaceVariant.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(raioBarra),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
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
    // O acumulado recebido fica à vista: senão o total parece encolher
    // sozinho à medida que ela dá baixa no que já entrou.
    final notas = [
      if (resumo.entradasNoMes > 0)
        'Inclui ${mostrarCentavos(resumo.entradasNoMes)} de salário e entradas',
      if (resumo.recebidoNoMes > 0)
        '${mostrarCentavos(resumo.recebidoNoMes)} já recebidos',
    ];
    final notaAReceber = notas.isEmpty ? null : notas.join(' · ');
    final aReceber = _Total(
      aoToque: () => abrirTela(context, const TelaAReceberDoMes()),
      rotulo: 'A receber no mês',
      valor: mostrarCentavos(resumo.aReceberNoMes),
      nota: notaAReceber,
      fundo: cores.tertiary,
      cor: cores.onTertiary,
    );
    return LayoutBuilder(
      builder: (context, limites) {
        final lado = limites.maxWidth >= 600;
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
              if (!lado) aReceber,
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    if (lado) Expanded(flex: 3, child: aReceber),
                    Expanded(
                      flex: 3,
                      child: _Total(
                        aoToque: () =>
                            abrirTela(context, const TelaAPagarDoMes()),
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
                                negativo
                                    ? Icons.trending_down
                                    : Icons.trending_up,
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
      },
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
                  // Numa linha só: o IntrinsicHeight mede supondo a largura
                  // mais apertada, e um rótulo que ali quebra em duas linhas
                  // reserva altura que a tela nunca usa.
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
              // O FittedBox encolhe o número para caber numa linha, mas na
              // medida intrínseca ele devolve o tamanho cheio: sem isto o
              // valor "quebra" só na conta da altura e sobra um vão embaixo.
              maxLines: 1,
              softWrap: false,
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
