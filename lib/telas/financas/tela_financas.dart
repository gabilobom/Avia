import '../comum/valores.dart';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/financas.dart';
import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/contas.dart';
import '../../dominio/financeiro.dart';
import '../../dominio/mensagens.dart';
import '../ajustes/tela_categorias.dart';
import '../comum/componentes.dart';
import '../comum/larguras.dart';
import '../comum/menu_da_conta.dart';
import '../comum/seletor_de_mes.dart';
import 'formulario_entrada.dart';
import 'graficos.dart';
import 'reservas.dart';

const _mesesNaComparacao = 6;

class TelaFinancas extends ConsumerWidget {
  const TelaFinancas({super.key});

  Future<void> _exportar(
    BuildContext context,
    DadosFinanceiros dados,
    DateTime mes,
  ) async {
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(csvDoMes(dados, mes)),
              mimeType: 'text/csv',
            ),
          ],
          fileNameOverrides: ['avia-${competenciaDe(mes)}.csv'],
        ),
      );
    } on Exception {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Não foi possível exportar')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dados = ref.watch(dadosFinanceirosProvider);
    return Scaffold(
      appBar: const Cabecalho(
        titulo: 'Finanças',
        subtitulo: 'Seu mês em resumo',
        acoes: [MenuDaConta()],
      ),
      body: dados == null
          ? const Center(child: CircularProgressIndicator())
          : _conteudo(context, ref, dados),
    );
  }

  Widget _conteudo(
    BuildContext context,
    WidgetRef ref,
    DadosFinanceiros dados,
  ) {
    final textos = Theme.of(context).textTheme;
    final mes = ref.watch(mesProvider);
    final f = financasDoMes(dados, mes);
    final historico = [
      for (var i = _mesesNaComparacao - 1; i >= 0; i--)
        DateTime(mes.year, mes.month - i),
    ];
    final porMes = [for (final m in historico) financasDoMes(dados, m)];
    String rotulo(DateTime m) => nomeDoMes(m).substring(0, 3);
    final categorias = f.porCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final orcamento = usoDoOrcamento(dados, mes);
    final doMes = dados.entradas
        .where((e) => competenciaDe(e.data) == competenciaDe(mes))
        .toList();
    final escolhida = ref.watch(pessoaDasFinancasProvider);
    final outraPessoa = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.id == escolhida && !p.ehEu)
        .firstOrNull;
    if (outraPessoa != null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          const SeletorDeMes(),
          _FiltroDePessoa(dados: dados, mes: mes),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Entradas, cartão, reservas e gráficos são só seus. '
              'Escolha Todos ou Eu para ver.',
              style: textos.bodySmall,
            ),
          ),
        ],
      );
    }

    Widget cartao(String titulo, Widget conteudo) => Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(titulo, style: textos.titleLarge),
            conteudo,
          ],
        ),
      ),
    );

    final decisoes = <Widget>[
      _FiltroDePessoa(dados: dados, mes: mes),
      _Resumo(financas: f, mes: mes),
      // Logo abaixo da sobra: limite estourado é o que pede decisão agora.
      DestaqueDoOrcamento(orcamentosEstourados(dados, mes)),
      if (orcamento.isNotEmpty)
        cartao(
          'Orçamento do mês',
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              for (final uso in orcamento)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(uso.categoria)),
                        Text(
                          '${mostrarCentavos(uso.gasto)} de '
                          '${mostrarCentavos(uso.limite)}',
                        ),
                      ],
                    ),
                    LinearProgressIndicator(
                      value: uso.proporcao.clamp(0, 1),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(raioBarra),
                      color: uso.proporcao >= 1
                          ? Theme.of(context).colorScheme.error
                          : uso.proporcao >= 0.8
                          ? atencaoDe(Theme.of(context)).fundo
                          : Theme.of(context).colorScheme.tertiary,
                    ),
                  ],
                ),
            ],
          ),
        ),
      const CartaoDeReservas(),
    ];
    final comparacoes = <Widget>[
      const _Secao('Ao longo dos meses'),
      // Os três gráficos num cartão só, com uma aba cada: empilhados, eram
      // três molduras iguais seguidas e ninguém olhava a terceira.
      _Graficos(
        abas: [
          (
            'Entradas e saídas',
            GraficoEntradasSaidas(
              meses: [
                for (final (i, m) in historico.indexed)
                  (rotulo(m), porMes[i].entradas, porMes[i].meusGastos),
              ],
            ),
          ),
          (
            'Para onde foi',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GraficoPizza(
                  fatias: [for (final c in categorias) (c.key, c.value)],
                  cores: {
                    for (final c in dados.categorias)
                      if (c.cor case final cor?) c.nome: Color(cor),
                  },
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => abrirTela(context, const TelaCategorias()),
                    icon: const Icon(Icons.label),
                    label: const Text('Categorias, cores e orçamento'),
                  ),
                ),
              ],
            ),
          ),
          (
            'Sobra',
            GraficoLinha(
              pontos: [
                for (final (i, m) in historico.indexed)
                  (rotulo(m), porMes[i].saldoPrevisto),
              ],
            ),
          ),
        ],
      ),
      const _Secao('Detalhes'),
      _Fechamento(dados: dados, mes: mes, financas: f),
      Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          leading: const Icon(Icons.table_rows),
          title: Text('Números do mês', style: textos.titleLarge),
          subtitle: const Text('Sobra, cartão e boletos conferidos'),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            _Quadro('Sobra do mês', [
              ('Entradas', f.entradas),
              ('Meus boletos', -f.meusBoletos),
              ('Minha parte do cartão', -f.minhaParteNoCartao),
              if (f.minhaParteNosRateios != 0)
                ('Minha parte dos rateios', -f.minhaParteNosRateios),
              ('Sobra', f.saldoPrevisto),
              // Retirada de reserva não é entrada: ela só desfaz o que
              // tinha sido guardado, então não entra na sobra livre.
              if (f.guardado > 0) ...[
                ('Guardado em reservas', -f.guardado),
                ('Sobra livre', f.sobraLivre),
              ] else if (f.guardado < 0)
                ('Retirado de reservas', -f.guardado),
            ]),
            _Quadro('Já aconteceu', [
              ('Entradas recebidas', f.entradasRecebidas),
              ('Recebido de cobranças', f.recebidoNoMes),
              ('Boletos pagos', -f.boletosPagos),
              ('Faturas pagas', -f.faturaPaga),
              ('Saldo realizado', f.saldoRealizado),
            ]),
            _Quadro('Cartão', [
              ('Total da fatura', f.fatura),
              ('Minha parte', f.minhaParteNoCartao),
              if (f.faturaPaga != 0) ('Já paga', f.faturaPaga),
              ('Será reembolsado', f.reembolsavelDoCartao),
              ('Falta receber deste mês', f.aReceber),
              ('Recebido neste mês', f.recebidoNoMes),
            ]),
            _Quadro('Boletos', [
              ('Meus, pagos', f.boletosPagos),
              ('Meus, pendentes', f.boletosPendentes),
              ('Da família (fora dos meus gastos)', f.boletosDaFamilia),
            ]),
            if (f.comprasSemCartao != 0)
              _Quadro('Compras e rateios sem cartão', [
                ('Total', f.comprasSemCartao),
                ('Será reembolsado', f.reembolsavelSemCartao),
                ('Minha parte', f.minhaParteNosRateios),
              ]),
          ],
        ),
      ),
    ];
    final entradas = <Widget>[
      if (doMes.isNotEmpty)
        cartao(
          'Entradas do mês',
          Column(
            children: [
              for (final Entrada entrada in doMes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(entrada.descricao),
                  subtitle: Text(
                    '${entrada.tipo.rotulo} · ${formatarData(entrada.data)}'
                    '${entrada.repetir || entrada.serieId != null ? ' · todo mês' : ''}',
                  ),
                  trailing: Text(mostrarCentavos(entrada.valor)),
                  onTap: () =>
                      abrirTela(context, FormularioEntrada(entrada: entrada)),
                ),
            ],
          ),
        ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _exportar(context, dados, mes),
        icon: const Icon(Icons.table_view),
        label: const Text('Exportar planilha do mês'),
      ),
    ];
    return LayoutBuilder(
      builder: (_, limites) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          const SeletorDeMes(),
          if (limites.maxWidth >= larguraDeDuasColunas)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: [
                for (final coluna in [
                  [...decisoes, ...entradas],
                  comparacoes,
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: coluna,
                    ),
                  ),
              ],
            )
          else ...[
            ...decisoes,
            ...comparacoes,
            ...entradas,
          ],
        ],
      ),
    );
  }
}

/// Divide a tela em blocos: o que pede decisão agora, a comparação entre
/// meses e os números de conferência.
class _Secao extends StatelessWidget {
  const _Secao(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 4),
    child: Text(texto, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _Graficos extends StatefulWidget {
  const _Graficos({required this.abas});

  final List<(String, Widget)> abas;

  @override
  State<_Graficos> createState() => _GraficosState();
}

class _GraficosState extends State<_Graficos> {
  int _aba = 0;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              segments: [
                for (final (i, (rotulo, _)) in widget.abas.indexed)
                  ButtonSegment(value: i, label: Text(rotulo)),
              ],
              selected: {_aba},
              showSelectedIcon: false,
              onSelectionChanged: (escolha) =>
                  setState(() => _aba = escolha.single),
            ),
          ),
          widget.abas[_aba].$2,
        ],
      ),
    ),
  );
}

class _Resumo extends StatelessWidget {
  const _Resumo({required this.financas, required this.mes});

  final Financas financas;
  final DateTime mes;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final negativo = financas.saldoPrevisto < 0;
    Widget item(String rotulo, int valor, IconData icone) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Row(
            spacing: 4,
            children: [
              Icon(icone, size: 14, color: cores.onSurfaceVariant),
              Flexible(
                child: Text(
                  rotulo,
                  style: tema.textTheme.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              mostrarCentavos(valor),
              style: tema.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
    final blocos = <(String, int, IconData)>[
      ('Entradas', financas.entradas, Icons.south_west),
      ('Boletos', financas.meusBoletos, Icons.receipt_long),
      ('Cartão', financas.minhaParteNoCartao, Icons.credit_card),
      if (financas.minhaParteNosRateios != 0)
        ('Rateios', financas.minhaParteNosRateios, Icons.groups),
      if (financas.guardado > 0) ('Guardado', financas.guardado, Icons.savings),
    ];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text('Sobra prevista', style: tema.textTheme.labelLarge),
            Text(
              mostrarCentavos(financas.saldoPrevisto),
              style: tema.textTheme.headlineMedium?.copyWith(
                color: negativo ? cores.error : cores.onSurface,
              ),
            ),
            Text(
              financas.guardado > 0
                  ? 'O que sobra das entradas de ${nomeDoMes(mes)} depois do '
                        'que sai do seu dinheiro, pago ou não. Livre depois '
                        'das reservas: '
                        '${mostrarCentavos(financas.sobraLivre)}'
                  : 'O que sobra das entradas de ${nomeDoMes(mes)} depois do '
                        'que sai do seu dinheiro, pago ou não',
              style: tema.textTheme.bodySmall,
            ),
            const Divider(height: 8),
            // Até três por linha. Numa linha só, cinco valores ficam com 56
            // pixels cada num aparelho estreito e o `FittedBox` encolhe o
            // número até não dar para ler.
            for (final linha in _emLinhasDeTres(blocos))
              Row(
                spacing: 12,
                children: [
                  for (final (rotulo, valor, icone) in linha)
                    item(rotulo, valor, icone),
                  for (var vazio = linha.length; vazio < 3; vazio++)
                    const Expanded(child: SizedBox.shrink()),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Quadro extends StatelessWidget {
  const _Quadro(this.titulo, this.linhas);

  final String titulo;
  final List<(String, int)> linhas;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(titulo, style: textos.titleLarge),
            for (final (nome, valor) in linhas)
              Row(
                spacing: 8,
                children: [
                  Expanded(child: Text(nome)),
                  Text(mostrarCentavos(valor), style: textos.titleSmall),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _FiltroDePessoa extends ConsumerWidget {
  const _FiltroDePessoa({required this.dados, required this.mes});

  final DadosFinanceiros dados;
  final DateTime mes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.ativo)
        .toList();
    final escolhida = ref.watch(pessoaDasFinancasProvider);
    final pessoa = pessoas.where((p) => p.id == escolhida).firstOrNull;
    final competencia = competenciaDe(mes);
    bool noMes(DateTime data) => competenciaDe(data) == competencia;
    final boletos = [
      if (pessoa != null)
        for (final item in dados.boletos)
          if (item.boleto.responsavelId == pessoa.id &&
              orcamentoDoBoleto(item.boleto) == competencia)
            item.boleto,
    ];
    final cobrancas = [
      if (pessoa != null)
        for (final item in dados.cobrancas)
          if (item.pessoa.id == pessoa.id && noMes(item.cobranca.vencimento))
            item,
    ];
    // Boleto pago vale o que saiu, como em `Financas.boletosPagos`: senão o
    // mesmo boleto apareceria com dois valores na mesma tela.
    int somaDosBoletos(bool Function(Boleto) filtro) =>
        boletos.where(filtro).fold(0, (soma, b) => soma + valorQueSaiu(b));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: DropdownButtonFormField<int?>(
            key: ValueKey(pessoa?.id),
            initialValue: pessoa?.id,
            decoration: const InputDecoration(labelText: 'Ver por quem paga'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              for (final p in pessoas)
                DropdownMenuItem(
                  value: p.id,
                  child: Text(p.ehEu ? 'Eu' : p.nome),
                ),
            ],
            onChanged: ref.read(pessoaDasFinancasProvider.notifier).escolher,
          ),
        ),
        if (pessoa != null)
          _Quadro(pessoa.ehEu ? 'Minhas contas' : 'Contas de ${pessoa.nome}', [
            ('Contas no mês', somaDosBoletos((_) => true)),
            ('Já pagas', somaDosBoletos((b) => b.pagoEm != null)),
            ('Falta pagar', somaDosBoletos((b) => b.pagoEm == null)),
            if (cobrancas.isNotEmpty) ...[
              (
                'Cobranças no mês',
                cobrancas.fold(0, (soma, c) => soma + c.cobranca.valor),
              ),
              ('Recebido', cobrancas.fold(0, (soma, c) => soma + c.recebido)),
              ('Falta receber', cobrancas.fold(0, (soma, c) => soma + c.saldo)),
            ],
          ]),
      ],
    );
  }
}

class _Fechamento extends ConsumerWidget {
  const _Fechamento({
    required this.dados,
    required this.mes,
    required this.financas,
  });

  final DadosFinanceiros dados;
  final DateTime mes;
  final Financas financas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoje = ref.watch(hojeProvider);
    final competencia = competenciaDe(mes);
    final doMes = [
      for (final item in dados.boletos)
        if (orcamentoDoBoleto(item.boleto) == competencia) item.boleto,
    ];
    int soma(bool Function(Boleto) filtro) =>
        doMes.where(filtro).fold(0, (s, b) => s + valorQueSaiu(b));
    final atrasadas = doMes.where(
      (b) => b.pagoEm == null && b.vencimento.isBefore(hoje),
    );
    return _Quadro('Fechamento de ${nomeDoMes(mes)}', [
      ('Contas pagas', soma((b) => b.pagoEm != null)),
      ('Em atraso (${atrasadas.length})', soma((b) => atrasadas.contains(b))),
      (
        'A vencer',
        soma((b) => b.pagoEm == null && !b.vencimento.isBefore(hoje)),
      ),
      ('Recebido', financas.recebidoNoMes),
      ('Falta receber', financas.aReceber),
    ]);
  }
}

List<List<(String, int, IconData)>> _emLinhasDeTres(
  List<(String, int, IconData)> itens,
) => [
  for (var i = 0; i < itens.length; i += 3)
    itens.sublist(i, i + 3 > itens.length ? itens.length : i + 3),
];
