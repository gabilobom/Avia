import '../cobrancas/acoes_da_compra.dart';
import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/comprometido.dart';
import '../../dominio/estratificacao.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../captura/secao_de_anexos.dart';
import '../cartoes/gastos_nos_cartoes.dart';
import '../cobrancas/formulario_compra.dart';
import '../cobrancas/formulario_fatura.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import 'tela_cartoes.dart';

class TelaCartao extends ConsumerStatefulWidget {
  const TelaCartao({super.key, required this.cartao});

  final CartaoDeCredito cartao;

  @override
  ConsumerState<TelaCartao> createState() => _TelaCartaoState();
}

class _TelaCartaoState extends ConsumerState<TelaCartao> {
  String? _competencia;

  @override
  Widget build(BuildContext context) {
    final cartao =
        (ref.watch(cartoesProvider).value ?? const [])
            .where((c) => c.id == widget.cartao.id)
            .firstOrNull ??
        widget.cartao;
    final parcelas =
        ref.watch(parcelasDoCartaoProvider(cartao.id)).value ?? const [];
    final cobrancas = (ref.watch(cobrancasProvider).value ?? const [])
        .where((c) => c.compra.cartaoId == cartao.id)
        .toList();
    final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
    // No cartão de outra pessoa, o que sobra da parcela é dela, não meu.
    final dono = pessoas
        .where((p) => p.id == (cartao.pessoaId ?? -1))
        .firstOrNull;
    final eu = dono ?? pessoas.where((p) => p.ehEu).firstOrNull;
    final digitadas = <String, Boleto>{
      for (final item
          in ref.watch(boletosProvider).value ?? const <BoletoDetalhado>[])
        if (item.boleto
            case Boleto(
              :final cartaoId,
              :final competencia?,
              valorDigitado: true,
              valorCentavos: _?,
            )
            when cartaoId == cartao.id)
          competencia: item.boleto,
    };
    final comCompras = estratificarFaturas(
      parcelas: parcelas,
      cobrancas: cobrancas,
      eu: eu,
    );
    // Fatura lançada só pelo total não tem compras, mas também é um mês.
    final faturas = [
      ...comCompras,
      for (final competencia in digitadas.keys)
        if (!comCompras.any((f) => f.competencia == competencia))
          FaturaEstratificada(competencia: competencia, partes: const []),
    ]..sort((a, b) => a.competencia.compareTo(b.competencia));
    final hoje = ref.watch(hojeProvider);
    final atual = faturas
        .where((f) => f.competencia == (_competencia ?? _padrao(faturas, hoje)))
        .firstOrNull;
    final boletoDoMes =
        (ref.watch(boletosProvider).value ?? const <BoletoDetalhado>[])
            .map((b) => b.boleto)
            .where(
              (b) =>
                  b.cartaoId == cartao.id &&
                  b.competencia != null &&
                  b.competencia == atual?.competencia,
            )
            .firstOrNull;
    final tema = Theme.of(context);
    final pagas = <String>{
      for (final item
          in ref.watch(boletosProvider).value ?? const <BoletoDetalhado>[])
        if (item.boleto.cartaoId == cartao.id &&
            item.boleto.pagoEm != null &&
            item.boleto.competencia != null)
          item.boleto.competencia!,
    };
    final emAberto = <String>{
      for (final item
          in ref.watch(boletosProvider).value ?? const <BoletoDetalhado>[])
        if (item.boleto.cartaoId == cartao.id &&
            item.boleto.pagoEm == null &&
            item.boleto.competencia != null)
          item.boleto.competencia!,
    };
    final limite = cartao.limite == null
        ? null
        : limiteDoCartao(
            limite: cartao.limite!,
            parcelas: parcelas,
            atual: competenciaDe(hoje),
            competenciasPagas: pagas,
            competenciasEmAberto: emAberto,
            faturasDigitadas: {
              for (final MapEntry(:key, value: fatura) in digitadas.entries)
                if (fatura.pagoEm == null) key: fatura.valorCentavos!,
            },
          );
    final futuro = comprometidoNoCartao(
      parcelas: parcelas,
      atual: competenciaDe(hoje),
      cobrancas: cobrancas,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(cartao.nome),
        actions: [
          IconButton(
            tooltip: 'Gastos por mês',
            onPressed: () =>
                abrirTela(context, TelaGastosNosCartoes(cartaoId: cartao.id)),
            icon: const Icon(Icons.bar_chart),
          ),
          IconButton(
            tooltip: 'Editar cartão',
            onPressed: () =>
                abrirTela(context, FormularioCartao(cartao: cartao)),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            abrirTela(context, FormularioCompra(cartaoId: cartao.id)),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Lançar compra'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            ListTile(
              leading: Icon(Icons.credit_card, color: corDoCartao(cartao)),
              title: Text(
                'Fecha dia ${cartao.fechamento}, vence dia ${cartao.vencimento}',
              ),
              subtitle: cartao.pessoaId == null
                  ? null
                  : Text(
                      'Cartão de ${dono?.nome ?? 'outra pessoa'} · '
                      'fora das suas contas',
                    ),
            ),
            if (limite != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Text(
                      limite.estourou
                          ? 'Passou do limite em '
                                '${mostrarCentavos(-limite.disponivel)}'
                          : 'Disponível: ${mostrarCentavos(limite.disponivel)}',
                      style: tema.textTheme.titleMedium?.copyWith(
                        color: limite.estourou
                            ? tema.colorScheme.error
                            : tema.colorScheme.onSurface,
                      ),
                    ),
                    LinearProgressIndicator(
                      value: limite.proporcao.clamp(0, 1).toDouble(),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(raioBarra),
                    ),
                    Text(
                      '${mostrarCentavos(limite.usado)} usados de '
                      '${mostrarCentavos(limite.limite)}, contando as '
                      'parcelas dos próximos meses',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            // Quanto as parcelas já lançadas vão pesar nas próximas faturas:
            // a fatura do mês não mostra o que já está gasto mais à frente.
            if (!futuro.vazio)
              ListTile(
                leading: const Icon(Icons.event_repeat),
                title: Text(
                  'Já comprometido nas próximas faturas: '
                  '${mostrarCentavos(futuro.total)} em ${futuro.meses} '
                  '${futuro.meses == 1 ? 'mês' : 'meses'}',
                ),
                subtitle: futuro.minhaParte == futuro.total
                    ? null
                    : Text(
                        cartao.pessoaId == null
                            ? 'Sua parte: ${mostrarCentavos(futuro.minhaParte)}'
                            : 'Parte do dono: '
                                  '${mostrarCentavos(futuro.minhaParte)}',
                      ),
              ),
            if (cartao.pessoaId == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: OutlinedButton.icon(
                  onPressed: () => abrirTela(
                    context,
                    FormularioFatura(
                      cartaoId: cartao.id,
                      competencia: atual?.competencia ?? competenciaDe(hoje),
                    ),
                  ),
                  icon: const Icon(Icons.request_quote),
                  label: const Text('Lançar o total da fatura'),
                ),
              ),
            if (faturas.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nenhuma compra neste cartão. Toque em "Lançar compra" '
                  'para registrar o que passou nele: a compra pode ser toda '
                  'sua, parcelada, assinatura ou dividida com outras pessoas.',
                  textAlign: TextAlign.center,
                ),
              )
            else ...[
              _Meses(
                faturas: faturas,
                escolhida: atual?.competencia,
                aoEscolher: (c) => setState(() => _competencia = c),
              ),
              if (atual != null) ...[
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Text(
                          'Total da fatura',
                          style: tema.textTheme.labelLarge,
                        ),
                        Text(
                          mostrarCentavos(
                            digitadas[atual.competencia]?.valorCentavos ??
                                atual.total,
                          ),
                          style: tema.textTheme.headlineMedium,
                        ),
                        if (digitadas.containsKey(atual.competencia))
                          Text(
                            atual.partes.isEmpty
                                ? 'Só o total foi lançado, sem as compras.'
                                : 'Total digitado por você. As compras '
                                      'lançadas somam '
                                      '${mostrarCentavos(atual.total)}.',
                            style: tema.textTheme.bodySmall,
                          ),
                        for (final parte in atual.partes)
                          _LinhaDaParte(
                            parte: parte,
                            total: atual.total,
                            rotuloProprio: cartao.pessoaId == null
                                ? 'Eu'
                                : dono?.nome ?? 'Dono do cartão',
                          ),
                        if (boletoDoMes != null)
                          SecaoDeAnexos(
                            boletoId: boletoDoMes.id,
                            rotulo: rotuloDoBoletoDaFatura,
                          ),
                      ],
                    ),
                  ),
                ),
                for (final parte in atual.partes)
                  Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      initiallyExpanded: parte.minha,
                      shape: const Border(),
                      title: Text(
                        parte.minha
                            ? cartao.pessoaId == null
                                  ? 'Minhas compras'
                                  : 'Compras de ${dono?.nome ?? 'quem é o dono'}'
                            : parte.pessoa?.nome ?? 'Pessoa',
                      ),
                      subtitle: Text('${parte.itens.length} compra(s)'),
                      trailing: Text(
                        mostrarCentavos(parte.total),
                        style: tema.textTheme.titleMedium,
                      ),
                      children: [
                        for (final item in parte.itens)
                          ListTile(
                            dense: true,
                            title: Text(item.titulo),
                            subtitle: Text(
                              'Compra de ${formatarData(item.compra.dataCompra)}'
                              '${item.compra.qtdParcelas > 1 ? ' · total ${mostrarCentavos(item.compra.valorTotal)} em '
                                        '${item.compra.qtdParcelas}x' : ''}',
                            ),
                            trailing: Text(mostrarCentavos(item.valor)),
                            onTap: () =>
                                abrirAcoesDaCompra(context, ref, item.compra),
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  String? _padrao(List<FaturaEstratificada> faturas, DateTime hoje) {
    if (faturas.isEmpty) return null;
    final mes = competenciaDe(hoje);
    return faturas
            .map((f) => f.competencia)
            .where((c) => c.compareTo(mes) >= 0)
            .firstOrNull ??
        faturas.last.competencia;
  }
}

class _Meses extends StatelessWidget {
  const _Meses({
    required this.faturas,
    required this.escolhida,
    required this.aoEscolher,
  });

  final List<FaturaEstratificada> faturas;
  final String? escolhida;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      children: [
        for (final fatura in faturas)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: ChoiceChip(
              label: Text(_rotulo(fatura.competencia)),
              selected: fatura.competencia == escolhida,
              onSelected: (_) => aoEscolher(fatura.competencia),
            ),
          ),
      ],
    ),
  );

  String _rotulo(String competencia) {
    final mes = DateTime.parse('$competencia-01');
    return '${nomeDoMes(mes).substring(0, 3)}/${mes.year % 100}';
  }
}

class _LinhaDaParte extends StatelessWidget {
  const _LinhaDaParte({
    required this.parte,
    required this.total,
    required this.rotuloProprio,
  });

  final PartePorPessoa parte;
  final int total;
  final String rotuloProprio;

  @override
  Widget build(BuildContext context) {
    final fracao = total == 0 ? 0.0 : parte.total / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                parte.minha ? rotuloProprio : parte.pessoa?.nome ?? 'Pessoa',
              ),
            ),
            Text(
              '${mostrarCentavos(parte.total)} · '
              '${(fracao * 100).round()}%',
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: fracao),
      ],
    );
  }
}
