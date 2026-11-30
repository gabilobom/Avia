import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';

class FormularioCobranca extends ConsumerStatefulWidget {
  const FormularioCobranca({super.key, this.item});

  final CobrancaDetalhada? item;

  @override
  ConsumerState<FormularioCobranca> createState() => _FormularioCobrancaState();
}

class _FormularioCobrancaState extends ConsumerState<FormularioCobranca> {
  final _chave = GlobalKey<FormState>();
  late final _atual = widget.item;
  late final _descricao = TextEditingController(text: _atual?.compra.descricao);
  late final _valor = TextEditingController(
    text: _atual == null ? '' : centavosParaCampo(_atual.cobranca.valor),
  );
  late int? _pessoaId = _atual?.pessoa.id;
  late DateTime? _dataCompra =
      _atual?.compra.dataCompra ?? ref.read(hojeProvider);
  late DateTime? _vencimento = _atual?.cobranca.vencimento;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _salvar() {
    final repositorio = ref.read(repositorioProvider);
    final dados = DadosCobranca(
      descricao: _descricao.text.trim(),
      valor: lerCentavos(_valor.text)!,
      pessoaId: _pessoaId!,
      dataCompra: _dataCompra!,
      vencimento: _vencimento!,
    );
    return _atual == null
        ? repositorio.criarCobranca(dados)
        : repositorio.atualizarCobranca(_atual, dados);
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    final confirmou = await confirmarExclusao(
      context,
      'A cobrança e seus recebimentos serão apagados.',
    );
    if (!confirmou) return;
    await repositorio.excluirCobranca(_atual!);
    navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => !p.ehEu && (p.ativo || p.id == _pessoaId))
        .toList();

    return Formulario(
      titulo: _atual == null ? 'Nova cobrança' : 'Cobrança',
      chave: _chave,
      aoSalvar: _salvar,
      aoExcluir: _atual == null ? null : _excluir,
      campos: [
        DropdownButtonFormField<int>(
          key: ValueKey(pessoas.length),
          initialValue: pessoas.any((p) => p.id == _pessoaId)
              ? _pessoaId
              : null,
          decoration: InputDecoration(
            labelText: 'Quem vai me pagar',
            helperText: pessoas.isEmpty
                ? 'Cadastre alguém na aba Pessoas'
                : null,
          ),
          items: [
            for (final pessoa in pessoas)
              DropdownMenuItem(value: pessoa.id, child: Text(pessoa.nome)),
          ],
          onChanged: (id) => setState(() => _pessoaId = id),
          validator: (id) => id == null ? 'Escolha a pessoa' : null,
        ),
        TextFormField(
          controller: _descricao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'O que foi comprado'),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe a descrição' : null,
        ),
        TextFormField(
          controller: _valor,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Valor',
            prefixText: 'R\$ ',
          ),
          validator: (texto) =>
              (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe um valor' : null,
        ),
        CampoData(
          rotulo: 'Data da compra',
          data: _dataCompra,
          aoMudar: (data) => setState(() => _dataCompra = data),
        ),
        CampoData(
          rotulo: 'Receber até',
          data: _vencimento,
          aoMudar: (data) => setState(() => _vencimento = data),
        ),
      ],
    );
  }
}
