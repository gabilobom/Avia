import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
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
                          color: corDe(cartao.cor),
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
  late int? _pessoaId = widget.cartao?.pessoaId ?? widget.pessoaId;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final repositorio = ref.read(repositorioProvider);
    await repositorio.salvarCartao(
      CartoesDeCreditoCompanion(
        nome: Value(_nome.text.trim()),
        fechamento: Value(_fechamento!),
        vencimento: Value(_vencimento!),
        cor: Value(_cor),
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
      'As faturas em aberto deste cartão saem de Contas. As compras e as '
      'faturas pagas ficam.',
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
        SeletorDeDono(
          pessoaId: _pessoaId,
          aoMudar: (id) => setState(() => _pessoaId = id),
        ),
        SeletorDeCor(cor: _cor, aoMudar: (cor) => setState(() => _cor = cor)),
        const Text(
          'Todo mês a fatura aparece em Contas com a soma das compras '
          'lançadas neste cartão. Se a fatura vier diferente, abra a conta e '
          'digite o valor certo.',
        ),
      ],
    );
  }
}
