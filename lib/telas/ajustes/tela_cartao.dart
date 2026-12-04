import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/estratificacao.dart';
import '../../dominio/mensagens.dart';
import '../cobrancas/formulario_compra.dart';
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
    final eu = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.ehEu)
        .firstOrNull;
    final faturas = estratificarFaturas(
      parcelas: parcelas,
      cobrancas: cobrancas,
      eu: eu,
    );
    final hoje = ref.watch(hojeProvider);
    final atual = faturas
        .where((f) => f.competencia == (_competencia ?? _padrao(faturas, hoje)))
        .firstOrNull;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(cartao.nome),
        actions: [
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
              leading: Icon(Icons.credit_card, color: corDe(cartao.cor)),
              title: Text(
                'Fecha dia ${cartao.fechamento}, vence dia ${cartao.vencimento}',
              ),
              subtitle: const Text(
                'Compras de outras pessoas entram aqui com as parcelas.',
              ),
            ),
            if (faturas.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nenhuma compra neste cartão. Toque em "Lançar compra" para '
                  'registrar o que você ou outra pessoa passou, com o número '
                  'de parcelas.',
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
                          mostrarCentavos(atual.total),
                          style: tema.textTheme.headlineMedium,
                        ),
                        for (final parte in atual.partes)
                          _LinhaDaParte(parte: parte, total: atual.total),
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
                            ? 'Minhas compras'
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
  const _LinhaDaParte({required this.parte, required this.total});

  final PartePorPessoa parte;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fracao = total == 0 ? 0.0 : parte.total / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(parte.minha ? 'Eu' : parte.pessoa?.nome ?? 'Pessoa'),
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
