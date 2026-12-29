import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../comum/campo_conta.dart';
import '../comum/campo_de_valor.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../pessoas/meios_da_pessoa.dart';
import 'tela_cartao.dart';

class TelaCartoes extends ConsumerWidget {
  const TelaCartoes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cartões de crédito')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioCartao()),
        icon: const Icon(Icons.add_card),
        label: const Text('Cartão'),
      ),
      body: SafeArea(
        child: Carregado(
          valor: ref.watch(cartoesProvider),
          construir: (cartoes) => cartoes.isEmpty
              ? const Vazio(
                  'Cadastre seus cartões para a fatura de cada um aparecer em '
                  'Contas, com aviso no vencimento.',
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    for (final cartao in cartoes)
                      ListTile(
                        leading: Icon(
                          Icons.credit_card,
                          color: corDoCartao(cartao),
                        ),
                        title: Text(cartao.nome),
                        subtitle: Text(
                          'Fecha dia ${cartao.fechamento}, vence dia '
                          '${cartao.vencimento}'
                          '${_dono(ref, cartao.pessoaId)}',
                        ),
                        onTap: () =>
                            abrirTela(context, TelaCartao(cartao: cartao)),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

String _dono(WidgetRef ref, int? pessoaId) {
  if (pessoaId == null) return '';
  final pessoa = (ref.watch(pessoasProvider).value ?? const [])
      .where((p) => p.id == pessoaId)
      .firstOrNull;
  return pessoa == null ? '' : ' · ${pessoa.nome}';
}

class FormularioCartao extends ConsumerStatefulWidget {
  const FormularioCartao({super.key, this.cartao, this.pessoaId});

  final CartaoDeCredito? cartao;
  final int? pessoaId;

  @override
  ConsumerState<FormularioCartao> createState() => _FormularioCartaoState();
}

class _FormularioCartaoState extends ConsumerState<FormularioCartao> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.cartao?.nome);
  late int? _fechamento = widget.cartao?.fechamento;
  late int? _vencimento = widget.cartao?.vencimento;
  late int? _cor = widget.cartao?.cor;
  late int? _contaId = widget.cartao?.contaId;
  late final _limite = TextEditingController(
    text: switch (widget.cartao?.limite) {
      final int centavos => centavosParaCampo(centavos),
      null => '',
    },
  );
  late int? _pessoaId = widget.cartao?.pessoaId ?? widget.pessoaId;

  @override
  void dispose() {
    _nome.dispose();
    _limite.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final repositorio = ref.read(repositorioProvider);
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion(
        nome: Value(_nome.text.trim()),
        fechamento: Value(_fechamento!),
        vencimento: Value(_vencimento!),
        limite: Value(lerCentavos(_limite.text)),
        cor: Value(_cor),
        contaId: Value(_pessoaId == null ? _contaId : null),
        pessoaId: Value(_pessoaId),
      ),
      id: widget.cartao?.id,
    );
    await repositorio.gerarRecorrencias(ref.read(hojeProvider));
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    if (!await confirmarExclusao(
      context,
      'As faturas em aberto deste cartão saem de Movimentos. As compras '
      'ficam, sem cartão, e as faturas pagas também ficam.',
    )) {
      return;
    }
    await repositorio.excluirCartao(widget.cartao!.id);
    navegador.pop();
  }

  DropdownButtonFormField<int> _dia(
    String rotulo,
    int? valor,
    ValueChanged<int?> aoMudar,
  ) => DropdownButtonFormField<int>(
    initialValue: valor,
    decoration: InputDecoration(labelText: rotulo),
    items: [
      for (var d = 1; d <= 31; d++)
        DropdownMenuItem(value: d, child: Text('Dia $d')),
    ],
    onChanged: aoMudar,
    validator: (dia) => dia == null ? 'Escolha o dia' : null,
  );

  @override
  Widget build(BuildContext context) {
    return Formulario(
      titulo: widget.cartao == null ? 'Novo cartão' : 'Cartão',
      chave: _chave,
      aoSalvar: _salvar,
      aoExcluir: widget.cartao == null ? null : _excluir,
      campos: [
        TextFormField(
          controller: _nome,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nome',
            hintText: 'Ex.: Nubank, Itaú',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe o nome do cartão' : null,
        ),
        _dia(
          'Fecha no dia',
          _fechamento,
          (d) => setState(() => _fechamento = d),
        ),
        _dia(
          'Vence no dia',
          _vencimento,
          (d) => setState(() => _vencimento = d),
        ),
        TextFormField(
          controller: _limite,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(
            labelText: 'Limite do cartão (opcional)',
            prefixText: 'R\$ ',
            helperText: 'Para ver quanto ainda dá para gastar',
          ),
          validator: (texto) =>
              texto!.trim().isNotEmpty && (lerCentavos(texto) ?? 0) <= 0
              ? 'Valor inválido'
              : null,
        ),
        SeletorDeDono(
          pessoaId: _pessoaId,
          aoMudar: (id) => setState(() => _pessoaId = id),
        ),
        if (_pessoaId == null)
          CampoConta(
            id: _contaId,
            rotulo: 'A fatura é debitada de',
            ajuda: 'A fatura do mês já vem com esta conta',
            aoMudar: (id) => setState(() => _contaId = id),
          ),
        SeletorDeCor(cor: _cor, aoMudar: (cor) => setState(() => _cor = cor)),
        Text(
          _pessoaId == null
              ? 'A fatura aparece em Contas nos meses em que há compra '
                    'lançada, com a soma das parcelas. Se a fatura vier '
                    'diferente, abra a conta e digite o valor certo.'
              : 'Cartão de outra pessoa: as compras entram aqui para você '
                    'acompanhar e cobrar, mas a fatura não vira conta sua a '
                    'pagar.',
        ),
      ],
    );
  }
}
