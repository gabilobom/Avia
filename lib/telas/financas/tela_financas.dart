import '../comum/valores.dart';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/financas.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/financeiro.dart';
import '../../dominio/mensagens.dart';
import '../ajustes/tela_categorias.dart';
import '../comum/componentes.dart';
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        const SeletorDeMes(),
        _FiltroDePessoa(dados: dados, mes: mes),
        _Resumo(financas: f, mes: mes),
        cartao(
          'Entradas e saídas',
          GraficoEntradasSaidas(
            meses: [
              for (final (i, m) in historico.indexed)
                (rotulo(m), porMes[i].entradas, porMes[i].meusGastos),
            ],
          ),
        ),
        cartao(
          'Para onde foi o dinheiro',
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
        cartao(
          'Saldo ao longo dos meses',
          GraficoLinha(
            pontos: [
              for (final (i, m) in historico.indexed)
                (rotulo(m), porMes[i].saldoPrevisto),
            ],
          ),
        ),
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
                        borderRadius: BorderRadius.circular(5),
                        color: uso.proporcao >= 1
                            ? Theme.of(context).colorScheme.error
                            : uso.proporcao >= 0.8
                            ? ouroDoOrcamento
                            : Theme.of(context).colorScheme.tertiary,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        const CartaoDeReservas(),
        _Fechamento(dados: dados, mes: mes, financas: f),
        Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            shape: const Border(),
            leading: const Icon(Icons.table_rows),
            title: Text('Detalhes do mês', style: textos.titleLarge),
            subtitle: const Text('Saldo, cartão e boletos em números'),
            childrenPadding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              _Quadro('Contas do mês', [
                ('Entradas', f.entradas),
                ('A receber do cartão', f.reembolsavel),
                ('Meus boletos', -f.meusBoletos),
                ('Fatura do cartão', -f.fatura),
                ('Saldo', f.saldoPrevisto),
              ]),
              _Quadro('Cartão', [
                ('Total da fatura', f.fatura),
                ('Minha parte', f.minhaParteNoCartao),
                ('Será reembolsado', f.reembolsavel),
                ('Falta receber deste mês', f.aReceber),
                ('Recebido neste mês', f.recebidoNoMes),
              ]),
              _Quadro('Boletos', [
                ('Meus, pagos', f.boletosPagos),
                ('Meus, pendentes', f.boletosPendentes),
                ('Da família (fora dos meus gastos)', f.boletosDaFamilia),
              ]),
            ],
          ),
        ),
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
      ],
    );
  }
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
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text('Saldo previsto', style: tema.textTheme.labelLarge),
            Text(
              mostrarCentavos(financas.saldoPrevisto),
              style: tema.textTheme.headlineMedium?.copyWith(
                color: negativo ? cores.error : cores.onSurface,
              ),
            ),
            Text(
              'Como deve fechar ${nomeDoMes(mes)}',
              style: tema.textTheme.bodySmall,
            ),
            const Divider(height: 8),
            Row(
              spacing: 12,
              children: [
                item('Entradas', financas.entradas, Icons.south_west),
                item('Boletos', financas.meusBoletos, Icons.receipt_long),
                item('Cartão', financas.minhaParteNoCartao, Icons.credit_card),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const ouroDoOrcamento = Color(0xFFEFA831);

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
              noMes(item.boleto.vencimento))
            item.boleto,
    ];
    final cobrancas = [
      if (pessoa != null)
        for (final item in dados.cobrancas)
          if (item.pessoa.id == pessoa.id && noMes(item.cobranca.vencimento))
            item,
    ];
    int somaDosBoletos(bool Function(Boleto) filtro) => boletos
        .where(filtro)
        .fold(0, (soma, b) => soma + (b.valorCentavos ?? 0));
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
        if (competenciaDe(item.boleto.vencimento) == competencia) item.boleto,
    ];
    int soma(bool Function(Boleto) filtro) =>
        doMes.where(filtro).fold(0, (s, b) => s + (b.valorCentavos ?? 0));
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
