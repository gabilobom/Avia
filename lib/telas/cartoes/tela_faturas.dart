import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/faturas.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../ajustes/tela_cartao.dart';
import '../ajustes/tela_cartoes.dart';
import '../captura/secao_de_anexos.dart';
import '../comum/campo_de_valor.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/seletor_de_mes.dart';
import '../comum/valores.dart';
import 'gastos_nos_cartoes.dart';

/// Todos os cartões com a fatura do mês, para comparar e lançar o total de
/// vários de uma vez. Irmã de TelaInvestimentos.
class TelaFaturas extends ConsumerStatefulWidget {
  const TelaFaturas({
    super.key,
    required this.pessoaId,
    required this.eu,
    this.lancando = false,
  });

  /// Nulo mostra os de todo mundo.
  final int? pessoaId;

  /// Quem é "eu", para o cartão sem dono contar como meu.
  final int? eu;

  /// Abre já com os campos de valor à mostra.
  final bool lancando;

  @override
  ConsumerState<TelaFaturas> createState() => _TelaFaturasState();
}

class _TelaFaturasState extends ConsumerState<TelaFaturas> {
  late bool _lancando = widget.lancando;
  final _campos = <int, TextEditingController>{};

  /// Boletos escolhidos para fatura que ainda não existe, pelo id do cartão.
  final _anexos = <int, List<AnexoEscolhido>>{};

  @override
  void dispose() {
    for (final campo in _campos.values) {
      campo.dispose();
    }
    super.dispose();
  }

  void _limpar() {
    _anexos.clear();
    for (final campo in _campos.values) {
      campo.clear();
    }
  }

  void _parar() => setState(() {
    _lancando = false;
    _limpar();
  });

  Future<void> _salvar(List<CartaoDeCredito> cartoes) async {
    final mensageiro = ScaffoldMessenger.of(context);
    final valores = {
      for (final c in cartoes)
        if (lerCentavos(_campos[c.id]?.text ?? '') case final valor?
            when valor > 0)
          c: valor,
    };
    final semTotal = cartoes
        .where(
          (c) =>
              (_anexos[c.id] ?? const []).isNotEmpty && !valores.containsKey(c),
        )
        .firstOrNull;
    if (semTotal != null) {
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            'Informe o total de ${semTotal.nome} para guardar o boleto.',
          ),
        ),
      );
      return;
    }
    if (valores.isNotEmpty) {
      final repositorio = ref.read(repositorioProvider);
      try {
        await repositorio.lancarFaturas(
          valores,
          competenciaDe(ref.read(mesProvider)),
          anexos: _anexos,
        );
        await repositorio.gerarRecorrencias(ref.read(hojeProvider));
      } on AlteracaoNaoPermitida catch (erro) {
        mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
        return;
      }
    }
    if (!mounted) return;
    _parar();
    mensageiro.showSnackBar(
      SnackBar(
        content: Text(switch (valores.length) {
          0 => 'Nenhuma fatura mudou',
          1 => '1 fatura lançada',
          final n => '$n faturas lançadas',
        }),
      ),
    );
  }

  Future<void> _pintar(CartaoDeCredito cartao) => showDialog<void>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: Text('Cor de ${cartao.nome}'),
      content: SingleChildScrollView(
        child: SeletorDeCor(
          cor: cartao.cor,
          aoMudar: (cor) async {
            Navigator.pop(dialogo);
            await ref
                .read(repositorioProvider)
                .salvarCartao(
                  CartoesDeCreditoCompanion(cor: Value(cor)),
                  id: cartao.id,
                );
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // O que foi digitado era para o mês que estava na tela.
    ref.listen(mesProvider, (_, _) => _limpar());
    final mes = ref.watch(mesProvider);
    final competencia = competenciaDe(mes);
    final anterior = competenciaDe(DateTime(mes.year, mes.month - 1));
    final cartoes = [
      for (final c
          in ref.watch(cartoesProvider).value ?? const <CartaoDeCredito>[])
        if (widget.pessoaId == null ||
            (c.pessoaId ?? widget.eu) == widget.pessoaId)
          c,
    ];
    final boletos =
        ref.watch(boletosProvider).value ?? const <BoletoDetalhado>[];
    final valores = valoresDasFaturas(
      parcelas: ref.watch(parcelasProvider).value ?? const [],
      boletos: boletos,
    );
    final faturas = {
      for (final item in boletos)
        if (item.boleto.competencia == competencia)
          item.boleto.cartaoId: item.boleto,
    };
    final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
    final podeLancar = cartoes.any((c) => c.pessoaId == null);
    final total = cartoes.fold(
      0,
      (soma, c) => soma + (valores[(c.id, competencia)] ?? 0),
    );
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_lancando ? 'Lançar faturas' : 'Cartões'),
        actions: [
          const BotaoDeVisibilidade(),
          if (!_lancando) ...[
            IconButton(
              tooltip: 'Gastos por mês',
              onPressed: () => abrirTela(
                context,
                TelaGastosNosCartoes(pessoaId: widget.pessoaId, eu: widget.eu),
              ),
              icon: const Icon(Icons.bar_chart),
            ),
            IconButton(
              tooltip: 'Novo cartão',
              onPressed: () => abrirTela(
                context,
                FormularioCartao(
                  pessoaId: widget.pessoaId == widget.eu
                      ? null
                      : widget.pessoaId,
                ),
              ),
              icon: const Icon(Icons.add),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              const SeletorDeMes(),
              Text(
                mostrarCentavos(total),
                style: tema.textTheme.headlineMedium,
              ),
              Text(
                _lancando
                    ? 'Preencha só as que já chegaram, com o total da fatura. '
                          'As outras ficam como estão.'
                    : 'Total das faturas de ${nomeDoMes(mes)}',
                style: tema.textTheme.bodySmall,
              ),
              if (cartoes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhum cartão ainda.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final c in cartoes)
                _Item(
                  cartao: c,
                  dono: pessoas.where((p) => p.id == c.pessoaId).firstOrNull,
                  fatura: faturas[c.id],
                  valor: valores[(c.id, competencia)],
                  anterior: valores[(c.id, anterior)],
                  campo:
                      _lancando &&
                          c.pessoaId == null &&
                          faturas[c.id]?.pagoEm == null
                      ? _campos.putIfAbsent(c.id, TextEditingController.new)
                      : null,
                  anexos: _anexos[c.id] ?? const [],
                  aoAnexar: (anexos) => setState(() => _anexos[c.id] = anexos),
                  lancando: _lancando,
                  aoPintar: () => _pintar(c),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: !podeLancar
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _lancando
                    ? Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _parar,
                              child: const Text('Cancelar'),
                            ),
                          ),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _salvar(cartoes),
                              child: const Text('Salvar faturas'),
                            ),
                          ),
                        ],
                      )
                    : FilledButton.icon(
                        onPressed: () => setState(() => _lancando = true),
                        icon: const Icon(Icons.edit),
                        label: const Text('Lançar faturas'),
                      ),
              ),
            ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.cartao,
    required this.dono,
    required this.fatura,
    required this.valor,
    required this.anterior,
    required this.campo,
    required this.anexos,
    required this.aoAnexar,
    required this.lancando,
    required this.aoPintar,
  });

  final CartaoDeCredito cartao;

  /// Nulo é meu.
  final Pessoa? dono;
  final Boleto? fatura;
  final int? valor;
  final int? anterior;
  final TextEditingController? campo;
  final List<AnexoEscolhido> anexos;
  final ValueChanged<List<AnexoEscolhido>> aoAnexar;
  final bool lancando;
  final VoidCallback aoPintar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = corDoCartao(cartao);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: lancando
            ? null
            : () => abrirTela(context, TelaCartao(cartao: cartao)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: 8,
                children: [
                  IconButton(
                    tooltip: 'Mudar a cor',
                    onPressed: aoPintar,
                    icon: CircleAvatar(
                      radius: 18,
                      backgroundColor: cor,
                      foregroundColor: corDoTextoSobre(cor),
                      child: const Icon(Icons.credit_card, size: 20),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cartao.nome, style: tema.textTheme.titleSmall),
                        Text(_situacao(), style: tema.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        valor == null ? 'Sem fatura' : mostrarCentavos(valor!),
                        style: tema.textTheme.titleMedium,
                      ),
                      if ((valor, anterior) case (final agora?, final antes?)
                          when agora != antes)
                        Text(
                          '${mostrarCentavos((agora - antes).abs())} '
                          '${agora > antes ? 'a mais' : 'a menos'}',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: agora > antes
                                ? tema.colorScheme.error
                                : null,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (campo case final campo?) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 0, 4),
                  child: TextField(
                    key: ValueKey('fatura ${cartao.id}'),
                    controller: campo,
                    keyboardType: tecladoDeValor,
                    textInputAction: TextInputAction.next,
                    inputFormatters: formatoDeValor,
                    decoration: InputDecoration(
                      labelText: 'Total da fatura',
                      prefixText: 'R\$ ',
                      hintText: valor == null
                          ? null
                          : centavosParaCampo(valor!),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
                  child: fatura != null
                      ? SecaoDeAnexos(
                          boletoId: fatura!.id,
                          rotulo: rotuloDoBoletoDaFatura,
                        )
                      : AnexosDaContaNova(
                          anexos: anexos,
                          aoMudar: aoAnexar,
                          rotulo: rotuloDoBoletoDaFatura,
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _situacao() => [
    ?dono?.nome,
    if (fatura?.pagoEm case final data?)
      'Paga em ${formatarData(data)}'
    else if (fatura case final fatura?)
      'Vence ${formatarData(fatura.vencimento)}'
    else
      'Fecha dia ${cartao.fechamento}, vence dia ${cartao.vencimento}',
  ].join(' · ');
}
