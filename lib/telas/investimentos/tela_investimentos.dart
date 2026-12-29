import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/indices.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/investimentos.dart';
import '../comum/campo_de_valor.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/valores.dart';
import 'formulario_investimento.dart';
import 'grafico_de_evolucao.dart';
import 'tela_investimento.dart';

/// Todos os investimentos numa lista só, para comparar e acertar o valor de
/// vários de uma vez, sem abrir um por um.
class TelaInvestimentos extends ConsumerStatefulWidget {
  const TelaInvestimentos({
    super.key,
    required this.pessoaId,
    required this.eu,
    this.ajustando = false,
  });

  /// Nulo mostra os de todo mundo.
  final int? pessoaId;

  /// Quem é "eu", para o investimento sem dono contar como meu.
  final int? eu;

  /// Abre já com os campos de valor à mostra.
  final bool ajustando;

  @override
  ConsumerState<TelaInvestimentos> createState() => _TelaInvestimentosState();
}

class _TelaInvestimentosState extends ConsumerState<TelaInvestimentos> {
  late bool _ajustando = widget.ajustando;
  final _campos = <int, TextEditingController>{};

  TextEditingController _campo(int id) =>
      _campos.putIfAbsent(id, TextEditingController.new);

  @override
  void dispose() {
    for (final campo in _campos.values) {
      campo.dispose();
    }
    super.dispose();
  }

  void _parar() => setState(() {
    _ajustando = false;
    for (final campo in _campos.values) {
      campo.clear();
    }
  });

  Future<void> _salvar() async {
    final mensageiro = ScaffoldMessenger.of(context);
    final valores = {
      for (final MapEntry(key: id, value: campo) in _campos.entries)
        id: ?lerCentavos(campo.text),
    };
    if (valores.isNotEmpty) {
      await ref
          .read(repositorioProvider)
          .informarValores(valores, ref.read(hojeProvider));
    }
    if (!mounted) return;
    _parar();
    mensageiro.showSnackBar(
      SnackBar(
        content: Text(switch (valores.length) {
          0 => 'Nenhum valor mudou',
          1 => '1 valor atualizado',
          final n => '$n valores atualizados',
        }),
      ),
    );
  }

  Future<void> _pintar(Investimento investimento) => showDialog<void>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: Text('Cor de ${investimento.nome}'),
      content: SingleChildScrollView(
        child: SeletorDeCor(
          cor: investimento.cor,
          aoMudar: (cor) async {
            Navigator.pop(dialogo);
            await ref
                .read(repositorioProvider)
                .salvarInvestimento(
                  InvestimentosCompanion(cor: Value(cor)),
                  id: investimento.id,
                );
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final posicoes = [
      for (final p in ref.watch(posicoesProvider))
        if (widget.pessoaId == null ||
            (p.investimento.pessoaId ?? widget.eu) == widget.pessoaId)
          p,
    ]..sort((a, b) => a.encerrado == b.encerrado ? 0 : (a.encerrado ? 1 : -1));
    final total = posicoes.fold(0, (soma, p) => soma + p.atual);
    final ganho = posicoes.fold(0, (soma, p) => soma + p.ganho);
    final porDia = posicoes.fold(0, (soma, p) => soma + (p.porDiaUtil ?? 0));
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_ajustando ? 'Atualizar valores' : 'Investimentos'),
        actions: [
          const BotaoDeVisibilidade(),
          if (!_ajustando) ...[
            IconButton(
              tooltip: 'Evolução',
              onPressed: () => abrirTela(
                context,
                TelaEvolucao(pessoaId: widget.pessoaId, eu: widget.eu),
              ),
              icon: const Icon(Icons.bar_chart),
            ),
            IconButton(
              tooltip: 'Novo investimento',
              onPressed: () => abrirTela(
                context,
                FormularioInvestimento(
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
              Text(
                mostrarCentavos(total),
                style: tema.textTheme.headlineMedium,
              ),
              Text(
                [
                  '${ganho < 0 ? 'Perdeu' : 'Rendeu'} '
                      '${mostrarCentavos(ganho.abs())}',
                  if (porDia > 0)
                    'cerca de ${mostrarCentavos(porDia)} por dia útil',
                ].join(' · '),
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: corDoGanho(context, ganho),
                ),
              ),
              if (_ajustando)
                Text(
                  'Preencha só os que quiser acertar, com o valor que o banco '
                  'mostra hoje. Os outros ficam como estão.',
                  style: tema.textTheme.bodySmall,
                ),
              if (posicoes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhum investimento ainda.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final p in posicoes)
                _Item(
                  posicao: p,
                  campo: _ajustando && !p.encerrado
                      ? _campo(p.investimento.id)
                      : null,
                  aoPintar: () => _pintar(p.investimento),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: posicoes.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _ajustando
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
                              onPressed: _salvar,
                              child: const Text('Salvar valores'),
                            ),
                          ),
                        ],
                      )
                    : FilledButton.icon(
                        onPressed: () => setState(() => _ajustando = true),
                        icon: const Icon(Icons.edit),
                        label: const Text('Atualizar valores'),
                      ),
              ),
            ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.posicao,
    required this.campo,
    required this.aoPintar,
  });

  final PosicaoDoInvestimento posicao;
  final TextEditingController? campo;
  final VoidCallback aoPintar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final investimento = posicao.investimento;
    final cor = corDoInvestimento(investimento);
    final rentabilidade = posicao.rentabilidade;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: campo != null
            ? null
            : () => abrirTela(context, TelaInvestimento(id: investimento.id)),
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
                      child: Icon(
                        iconeDoInvestimento(investimento.tipo),
                        size: 20,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          investimento.nome,
                          style: tema.textTheme.titleSmall,
                        ),
                        Text(
                          '${investimento.tipo.rotulo} · '
                          '${rotuloDaTaxa(investimento)}',
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        posicao.encerrado
                            ? 'Resgatado'
                            : mostrarCentavos(posicao.atual),
                        style: tema.textTheme.titleMedium,
                      ),
                      if (rentabilidade != null)
                        Text(
                          '${posicao.ganho < 0 ? '-' : '+'}'
                          '${mostrarCentavos(posicao.ganho.abs())} '
                          '(${porcentagem(rentabilidade)})',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: corDoGanho(context, posicao.ganho),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (campo case final campo?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 0, 4),
                  child: TextField(
                    key: ValueKey('valor ${investimento.id}'),
                    controller: campo,
                    keyboardType: tecladoDeValor,
                    textInputAction: TextInputAction.next,
                    inputFormatters: formatoDeValor,
                    decoration: InputDecoration(
                      labelText: 'Vale hoje no banco',
                      prefixText: 'R\$ ',
                      hintText: centavosParaCampo(posicao.atual),
                    ),
                  ),
                )
              else if (_rodape() case final texto when texto.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 4),
                  child: Text(texto, style: tema.textTheme.bodySmall),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _rodape() => [
    if (posicao.porDiaUtil case final porDia? when porDia > 0)
      'Rende cerca de ${mostrarCentavos(porDia)} por dia útil',
    if (posicao.investimento.atualizadoEm case final data?)
      'valor informado em ${formatarData(data)}',
  ].join(' · ');
}
