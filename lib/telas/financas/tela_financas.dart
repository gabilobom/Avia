import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/financeiro.dart';
import '../../dominio/mensagens.dart';
import '../comum/componentes.dart';
import 'formulario_entrada.dart';

const _mesesNaComparacao = 6;

class TelaFinancas extends ConsumerStatefulWidget {
  const TelaFinancas({super.key});

  @override
  ConsumerState<TelaFinancas> createState() => _TelaFinancasState();
}

class _TelaFinancasState extends ConsumerState<TelaFinancas> {
  late DateTime _mes = DateTime(
    ref.read(hojeProvider).year,
    ref.read(hojeProvider).month,
  );

  void _mudarMes(int passo) =>
      setState(() => _mes = DateTime(_mes.year, _mes.month + passo));

  Future<void> _exportar(DadosFinanceiros dados) async {
    final nome = 'avia-${competenciaDe(_mes)}.csv';
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(csvDoMes(dados, _mes)),
              mimeType: 'text/csv',
            ),
          ],
          fileNameOverrides: [nome],
        ),
      );
    } on Exception {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Não foi possível exportar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final boletos = ref.watch(boletosProvider).value;
    final cobrancas = ref.watch(cobrancasProvider).value;
    final parcelas = ref.watch(parcelasProvider).value;
    final recebimentos = ref.watch(recebimentosProvider).value;
    final entradas = ref.watch(entradasProvider).value;
    final categorias = ref.watch(categoriasProvider).value;
    final dados =
        boletos == null ||
            cobrancas == null ||
            parcelas == null ||
            recebimentos == null ||
            entradas == null ||
            categorias == null
        ? null
        : DadosFinanceiros(
            boletos: boletos,
            cobrancas: cobrancas,
            parcelas: parcelas,
            recebimentos: recebimentos,
            entradas: entradas,
            categorias: categorias,
          );

    return Scaffold(
      appBar: const Cabecalho(
        titulo: 'Finanças',
        subtitulo: 'Seu mês em resumo',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioEntrada()),
        icon: const Icon(Icons.add),
        label: const Text('Entrada'),
      ),
      body: dados == null
          ? const Center(child: CircularProgressIndicator())
          : _conteudo(context, dados),
    );
  }

  Widget _conteudo(BuildContext context, DadosFinanceiros dados) {
    final textos = Theme.of(context).textTheme;
    final f = financasDoMes(dados, _mes);
    final historico = [
      for (var i = _mesesNaComparacao - 1; i >= 0; i--)
        DateTime(_mes.year, _mes.month - i),
    ];
    final gastos = [
      for (final mes in historico) financasDoMes(dados, mes).meusGastos,
    ];
    final categorias = f.porCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final doMes = dados.entradas
        .where((e) => competenciaDe(e.data) == competenciaDe(_mes))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mês anterior',
              onPressed: () => _mudarMes(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${nomeDoMes(_mes)} de ${_mes.year}',
                textAlign: TextAlign.center,
                style: textos.titleLarge,
              ),
            ),
            IconButton(
              tooltip: 'Próximo mês',
              onPressed: () => _mudarMes(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        _Quadro('Saldo previsto', [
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
        _Barras('Meus gastos por categoria', [
          for (final c in categorias) (c.key, c.value),
        ]),
        _Barras('Meus gastos nos últimos meses', [
          for (final (i, mes) in historico.indexed)
            ('${nomeDoMes(mes)} ${mes.year}', gastos[i]),
        ]),
        if (doMes.isNotEmpty)
          Card(
            child: Column(
              children: [
                for (final Entrada entrada in doMes)
                  ListTile(
                    title: Text(entrada.descricao),
                    subtitle: Text(formatarData(entrada.data)),
                    trailing: Text(formatarCentavos(entrada.valor)),
                    onTap: () =>
                        abrirTela(context, FormularioEntrada(entrada: entrada)),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _exportar(dados),
          icon: const Icon(Icons.table_view),
          label: const Text('Exportar planilha do mês'),
        ),
      ],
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
                  Text(formatarCentavos(valor), style: textos.titleSmall),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Barras extends StatelessWidget {
  const _Barras(this.titulo, this.itens);

  final String titulo;
  final List<(String, int)> itens;

  @override
  Widget build(BuildContext context) {
    final maior = itens.fold(0, (m, i) => i.$2 > m ? i.$2 : m);
    final cores = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleLarge),
            if (maior <= 0) const Text('Sem gastos para mostrar.'),
            if (maior > 0)
              for (final (nome, valor) in itens)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(child: Text(nome)),
                        Text(formatarCentavos(valor)),
                      ],
                    ),
                    LinearProgressIndicator(
                      value: valor / maior,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                      color: cores.tertiary,
                      backgroundColor: cores.secondaryContainer,
                    ),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}
