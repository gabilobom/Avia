import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/indices.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/indices.dart';
import '../../dominio/investimentos.dart';
import '../comum/componentes.dart';
import '../comum/dialogo_de_valor.dart';
import '../comum/valores.dart';
import 'formulario_investimento.dart';
import 'grafico_de_evolucao.dart';

String porcentagem(double fracao) {
  final texto = (fracao * 100).toStringAsFixed(2).replaceAll('.', ',');
  return '${fracao > 0 ? '+' : ''}$texto%';
}

/// Como está um investimento: quanto vale, quanto rendeu, quando dá para
/// tirar e o que entrou e saiu dele.
class TelaInvestimento extends ConsumerWidget {
  const TelaInvestimento({super.key, required this.id});

  final int id;

  Future<void> _mover(
    BuildContext context,
    WidgetRef ref,
    PosicaoDoInvestimento posicao, {
    required bool aporte,
  }) async {
    final investimento = posicao.investimento;
    final mensageiro = ScaffoldMessenger.of(context);
    final resposta = await pedirValorEConta(
      context,
      titulo: aporte ? 'Quanto aplicou?' : 'Quanto resgatou?',
      rotuloDaConta: aporte ? 'Saiu de qual conta' : 'Caiu em qual conta',
      contaInicial: null,
      botao: aporte ? 'Aplicar' : 'Resgatar',
      comConta: investimento.pessoaId == null,
      opcao: aporte ? null : 'Resgatei tudo',
      // O rendimento conta do dia do depósito, que nem sempre é hoje.
      dataInicial: aporte ? ref.read(hojeProvider) : null,
      ajudaDaData: aporte && investimento.atualizadoEm != null
          ? 'Antes de ${formatarData(investimento.atualizadoEm!)} o app '
                'entende que o depósito já está no valor que você informou.'
          : null,
    );
    final valor = resposta?.valor;
    if (resposta == null || valor == null || valor <= 0) return;
    if (resposta.data?.isAfter(ref.read(hojeProvider)) ?? false) {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('O depósito não pode ser no futuro.')),
      );
      return;
    }
    if (!aporte && !resposta.marcado && valor > posicao.atual) {
      mensageiro.showSnackBar(
        const SnackBar(
          content: Text(
            'É mais do que ele vale hoje. Atualize quanto vale ou marque '
            '"Resgatei tudo".',
          ),
        ),
      );
      return;
    }
    try {
      await ref
          .read(repositorioProvider)
          .movimentarInvestimento(
            investimentoId: investimento.id,
            valor: aporte ? valor : -valor,
            data: resposta.data ?? ref.read(hojeProvider),
            contaId: resposta.contaId,
            tudo: resposta.marcado,
          );
    } on AlteracaoNaoPermitida catch (erro) {
      mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
    }
  }

  Future<void> _atualizar(
    BuildContext context,
    WidgetRef ref,
    PosicaoDoInvestimento posicao,
  ) async {
    final resposta = await pedirValorEConta(
      context,
      titulo: 'Quanto vale hoje?',
      rotuloDaConta: '',
      comConta: false,
      botao: 'Atualizar',
      valorInicial: posicao.atual,
    );
    final valor = resposta?.valor;
    if (valor == null) return;
    await ref
        .read(repositorioProvider)
        .salvarInvestimento(
          InvestimentosCompanion(
            valorAtual: Value(valor),
            atualizadoEm: Value(ref.read(hojeProvider)),
          ),
          id: posicao.investimento.id,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final investimento = (ref.watch(investimentosProvider).value ?? const [])
        .where((i) => i.id == id)
        .firstOrNull;
    if (investimento == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final todos =
        ref.watch(movimentosDeInvestimentoProvider).value ??
        const <MovimentoDeInvestimento>[];
    final movimentos = [
      for (final m in todos)
        if (m.investimentoId == id) m,
    ];
    final indices = ref.watch(indicesProvider).value ?? const {};
    final serie = serieDoIndexador(investimento.indexador);
    final taxas = indices[serie];
    final posicao = posicaoDoInvestimento(
      investimento,
      movimentos,
      ref.watch(hojeProvider),
      indices: indices,
    );
    final tema = Theme.of(context);
    final ganho = posicao.ganho;
    final corDoGanho = ganho < 0 ? tema.colorScheme.error : null;
    final contas = ref.watch(contasBancariasProvider).value ?? const [];

    Widget linha(String rotulo, String valor, {Color? cor}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(rotulo)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.w600, color: cor),
            ),
          ),
        ],
      ),
    );

    final vence = posicao.diasParaVencer;
    final resgate = switch (posicao.resgate) {
      Resgate.diario => 'Liquidez diária',
      Resgate.liberado => 'Liberado para resgate',
      Resgate.vencido => 'Venceu: já pode resgatar',
      Resgate.naCarencia =>
        'Em carência ${prazoPorExtenso(investimento.carenciaAte!.difference(posicao.hoje).inDays)}',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(investimento.nome),
        actions: [
          const BotaoDeVisibilidade(),
          IconButton(
            tooltip: 'Editar',
            onPressed: () => abrirTela(
              context,
              FormularioInvestimento(investimento: investimento),
            ),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      posicao.encerrado
                          ? 'Resgatado'
                          : posicao.estimado
                          ? 'Vale hoje (estimativa)'
                          : 'Vale hoje',
                      style: tema.textTheme.labelLarge,
                    ),
                    Text(
                      mostrarCentavos(posicao.atual),
                      style: tema.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      !posicao.temRendimento && !posicao.encerrado
                          ? 'Ainda sem o valor do extrato: mostra só o que '
                                'foi aplicado.'
                          : '${ganho >= 0 ? 'Rendeu' : 'Perdeu'} '
                                '${mostrarCentavos(ganho.abs())}'
                                '${posicao.rentabilidade == null ? '' : ' (${porcentagem(posicao.rentabilidade!)})'}',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: corDoGanho,
                      ),
                    ),
                    if (investimento.atualizadoEm case final data?)
                      Text(
                        'Você informou o valor em ${formatarData(data)}',
                        style: tema.textTheme.bodySmall,
                      ),
                    if (posicao.porDiaUtil case final porDia? when porDia > 0)
                      Text(
                        'Rende cerca de ${mostrarCentavos(porDia)} por dia '
                        'útil',
                        style: tema.textTheme.bodySmall,
                      ),
                    if (posicao.estimado && !posicao.encerrado)
                      Text(switch ((serie, taxas?.ultimoDia)) {
                        (SerieDoBc.ipca, final DateTime mes) =>
                          'Calculado com o IPCA publicado até '
                              '${mes.month.toString().padLeft(2, '0')}/${mes.year}.',
                        (_, final DateTime dia) =>
                          'Calculado com o ${serie!.rotulo} do Banco Central '
                              'até ${formatarData(dia)}.',
                        _ => 'Calculado pela taxa contratada.',
                      }, style: tema.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () =>
                        _mover(context, ref, posicao, aporte: true),
                    icon: const Icon(Icons.add),
                    label: const Text('Aplicar'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _mover(context, ref, posicao, aporte: false),
                    icon: const Icon(Icons.south_west),
                    label: const Text('Resgatar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _atualizar(context, ref, posicao),
              icon: const Icon(Icons.refresh),
              label: const Text('Atualizar quanto vale'),
            ),
            const SizedBox(height: 16),
            Text('Evolução', style: tema.textTheme.titleMedium),
            const SizedBox(height: 8),
            PainelDeEvolucao(investimentos: [investimento]),
            const SizedBox(height: 16),
            Text('Detalhes', style: tema.textTheme.titleMedium),
            linha('Tipo', investimento.tipo.rotulo),
            if (investimento.instituicao case final banco?)
              linha('Onde está', banco),
            linha('Rendimento', rotuloDaTaxa(investimento)),
            if (serie != null && serie != SerieDoBc.ipca)
              if (taxas?.anual case final anual?)
                linha(
                  '${serie.rotulo} em ${formatarData(taxas!.ultimoDia!)}',
                  '${(anual * 100).toStringAsFixed(2).replaceAll('.', ',')}% ao ano',
                ),
            linha('Aplicado', mostrarCentavos(posicao.aplicado)),
            if (posicao.resgatado > 0)
              linha('Já resgatado', mostrarCentavos(posicao.resgatado)),
            linha('Desde', formatarData(investimento.aplicadoEm)),
            if (investimento.vencimento case final data?)
              linha(
                'Vencimento',
                '${formatarData(data)} · ${prazoPorExtenso(vence!)}',
              ),
            linha('Resgate', resgate),
            if (posicao.projecaoNoVencimento case final projecao?)
              linha('No vencimento (estimativa)', mostrarCentavos(projecao)),
            if (posicao.irEstimado case final ir? when !posicao.encerrado) ...[
              const Divider(),
              linha(
                investimento.tipo.tributacao == Tributacao.isenta
                    ? 'IR'
                    : 'IR se resgatar hoje (estimativa)',
                investimento.tipo.tributacao == Tributacao.isenta
                    ? 'Isento'
                    : '- ${mostrarCentavos(ir)}',
              ),
              linha(
                'Líquido se resgatar hoje',
                mostrarCentavos(posicao.liquidoEstimado!),
              ),
              if (investimento.tipo.tributacao == Tributacao.regressiva)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Tabela regressiva: ${(aliquotaDeIr(posicao.diasAplicado) * 100).toStringAsFixed(1).replaceAll('.', ',')}% '
                    'após ${posicao.diasAplicado} dias. Não inclui IOF nem '
                    'taxas; confira no extrato.',
                    style: tema.textTheme.bodySmall,
                  ),
                ),
            ],
            const SizedBox(height: 16),
            Text('Movimentos', style: tema.textTheme.titleMedium),
            if (movimentos.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Nada aplicado ainda.',
                  style: tema.textTheme.bodySmall,
                ),
              ),
            for (final m in movimentos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  m.valor > 0 ? Icons.north_east : Icons.south_west,
                ),
                title: Text(
                  '${m.valor > 0 ? 'Aplicação' : 'Resgate'} de '
                  '${mostrarCentavos(m.valor.abs())}',
                ),
                subtitle: Text(
                  [
                    formatarData(m.data),
                    if (contas.where((c) => c.id == m.contaId).firstOrNull
                        case final conta?)
                      '${m.valor > 0 ? 'de' : 'para'} ${conta.nome}',
                  ].join(' · '),
                ),
                trailing: IconButton(
                  tooltip: 'Excluir movimento',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final repositorio = ref.read(repositorioProvider);
                    if (!await confirmarExclusao(
                      context,
                      'O movimento será apagado e o saldo da conta volta a '
                      'como estava.',
                    )) {
                      return;
                    }
                    await repositorio.excluirMovimentoDeInvestimento(m.id);
                  },
                ),
              ),
            if (investimento.observacao case final texto?) ...[
              const SizedBox(height: 16),
              Text(texto, style: tema.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

IconData iconeDoInvestimento(TipoDeInvestimento tipo) =>
    tipo == TipoDeInvestimento.cofrinho ? Icons.savings : Icons.trending_up;
