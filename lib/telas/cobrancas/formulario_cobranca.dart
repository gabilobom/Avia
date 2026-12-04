import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../comum/campo_de_valor.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/modelos.dart';
import '../../dominio/parcelamento.dart';
import '../captura/secao_de_anexos.dart';
import '../comum/campo_categoria.dart';
import '../comum/componentes.dart';
import 'formulario_compra.dart';

enum _Exclusao { cobranca, compra }

class FormularioCobranca extends ConsumerStatefulWidget {
  const FormularioCobranca({super.key, required this.item});

  final CobrancaDetalhada item;

  @override
  ConsumerState<FormularioCobranca> createState() => _FormularioCobrancaState();
}

class _FormularioCobrancaState extends ConsumerState<FormularioCobranca> {
  final _chave = GlobalKey<FormState>();
  late final _atual = widget.item;
  late final _descricao = TextEditingController(text: _atual.compra.descricao);
  late final _valor = TextEditingController(
    text: centavosParaCampo(_atual.cobranca.valor),
  );
  late int? _pessoaId = _atual.pessoa.id;
  late int? _categoriaId = _atual.compra.categoriaId;
  late DateTime? _dataCompra = _atual.compra.dataCompra;
  late DateTime? _vencimento = _atual.cobranca.vencimento;
  late final _parcelas = TextEditingController(
    text: '${_atual.compra.qtdParcelas}',
  );
  bool _igualar = false;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    _parcelas.dispose();
    super.dispose();
  }

  String? _validarValor(String texto) {
    final valor = lerCentavos(texto) ?? 0;
    if (valor <= 0) return 'Informe um valor';
    if (valor < _atual.recebido) {
      return 'Já foi recebido ${formatarCentavos(_atual.recebido)}';
    }
    return null;
  }

  int? get _quantidade {
    final numero = int.tryParse(_parcelas.text.trim());
    return numero != null && numero >= 1 && numero <= maximoDeParcelas
        ? numero
        : null;
  }

  Future<bool> _tentarSalvar() async {
    final repositorio = ref.read(repositorioProvider);
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await repositorio.atualizarCobranca(
        _atual,
        DadosCobranca(
          descricao: _descricao.text.trim(),
          valor: lerCentavos(_valor.text)!,
          pessoaId: _pessoaId!,
          dataCompra: _dataCompra!,
          vencimento: _vencimento!,
          categoriaId: _categoriaId,
        ),
      );
      final quantidade = _quantidade ?? _atual.compra.qtdParcelas;
      if (!_atual.compra.mensal) {
        await repositorio.alterarParcelamento(
          _atual,
          quantidade: quantidade,
          igualarValor: _igualar,
        );
      }
      return true;
    } on AlteracaoNaoPermitida catch (erro) {
      mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
      return false;
    }
  }

  Future<void> _receberParte() async {
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    final navegador = Navigator.of(context);
    final mensageiro = ScaffoldMessenger.of(context);
    var texto = '';
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Quanto você recebeu?'),
        content: TextField(
          autofocus: true,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(prefixText: 'R\$ '),
          onChanged: (valor) => texto = valor,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Registrar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    try {
      await repositorio.receberParte(
        _atual.cobranca.id,
        lerCentavos(texto) ?? 0,
        hoje,
      );
    } on AlteracaoNaoPermitida catch (erro) {
      mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
      return;
    }
    navegador.pop();
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    final todas = ref.read(cobrancasProvider).value ?? const [];
    final daCompra = todas.where((c) => c.compra.id == _atual.compra.id).length;
    final escolha = await showDialog<_Exclusao>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Excluir?'),
        content: Text(
          daCompra > 1
              ? 'Esta compra tem $daCompra cobranças. Os recebimentos do que '
                    'for excluído também serão apagados.'
              : 'A cobrança e seus recebimentos serão apagados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo),
            child: const Text('Cancelar'),
          ),
          if (daCompra > 1)
            TextButton(
              onPressed: () => Navigator.pop(dialogo, _Exclusao.compra),
              child: const Text('A compra inteira'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, _Exclusao.cobranca),
            child: Text(daCompra > 1 ? 'Só esta' : 'Excluir'),
          ),
        ],
      ),
    );
    if (escolha == null) return;
    switch (escolha) {
      case _Exclusao.cobranca:
        await repositorio.excluirCobranca(_atual);
      case _Exclusao.compra:
        await repositorio.excluirCompra(_atual.compra.id);
    }
    navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => !p.ehEu && (p.ativo || p.id == _pessoaId))
        .toList();

    return Formulario(
      titulo: _atual.titulo,
      chave: _chave,
      antesDeSalvar: _tentarSalvar,
      aoSalvar: () async {},
      aoExcluir: _excluir,
      campos: [
        DropdownButtonFormField<int>(
          key: ValueKey(pessoas.length),
          initialValue: pessoas.any((p) => p.id == _pessoaId)
              ? _pessoaId
              : null,
          decoration: InputDecoration(
            labelText: 'Quem vai me pagar',
            helperText: _atual.recebido > 0
                ? 'Desfaça o recebimento para trocar a pessoa'
                : null,
          ),
          items: [
            for (final pessoa in pessoas)
              DropdownMenuItem(value: pessoa.id, child: Text(pessoa.nome)),
          ],
          onChanged: _atual.recebido > 0
              ? null
              : (id) => setState(() => _pessoaId = id),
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
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(
            labelText: 'Valor',
            prefixText: 'R\$ ',
          ),
          validator: (texto) => _validarValor(texto!),
        ),
        if (!_atual.compra.mensal) ...[
          TextFormField(
            controller: _parcelas,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Parcelas da compra',
              helperText:
                  'Hoje são ${_atual.compra.qtdParcelas}. Aumente para criar '
                  'as parcelas que faltam.',
            ),
            onChanged: (_) => setState(() {}),
            validator: (_) =>
                _quantidade == null ? 'De 1 a $maximoDeParcelas' : null,
          ),
          if ((_quantidade ?? 1) > 1)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Usar este valor em todas as parcelas'),
              subtitle: const Text(
                'As parcelas novas e as ainda não recebidas ficam com o valor '
                'e a pessoa desta.',
              ),
              value: _igualar,
              onChanged: (valor) => setState(() => _igualar = valor ?? false),
            ),
        ],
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
        CampoCategoria(
          id: _categoriaId,
          aoMudar: (id) => setState(() => _categoriaId = id),
        ),
        if (_atual.saldo > 0)
          OutlinedButton.icon(
            onPressed: _receberParte,
            icon: const Icon(Icons.payments),
            label: Text(
              'Receber uma parte (falta ${formatarCentavos(_atual.saldo)})',
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => abrirTela(context, FormularioCompra(modelo: _atual)),
          icon: const Icon(Icons.copy_all),
          label: const Text('Duplicar compra'),
        ),
        if (_atual.compra.qtdParcelas > 1 && !_atual.compra.mensal)
          _TodasAsParcelas(item: _atual),
        SecaoDeAnexos(cobrancaId: _atual.cobranca.id),
        if (_atual.compra.mensal)
          OutlinedButton.icon(
            onPressed: () async {
              final mensageiro = ScaffoldMessenger.of(context);
              final navegador = Navigator.of(context);
              await ref
                  .read(repositorioProvider)
                  .pararCompraMensal(_atual.compra.id);
              mensageiro.showSnackBar(
                const SnackBar(
                  content: Text('Não serão criadas novas cobranças'),
                ),
              );
              navegador.pop();
            },
            icon: const Icon(Icons.event_busy),
            label: const Text('Parar de repetir todo mês'),
          ),
      ],
    );
  }
}

class _TodasAsParcelas extends ConsumerWidget {
  const _TodasAsParcelas({required this.item});

  final CobrancaDetalhada item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todas =
        <CobrancaDetalhada>[
          for (final c
              in ref.watch(cobrancasProvider).value ??
                  const <CobrancaDetalhada>[])
            if (c.compra.id == item.compra.id) c,
        ]..sort((a, b) {
          final porNumero = a.parcela.numero.compareTo(b.parcela.numero);
          return porNumero != 0
              ? porNumero
              : a.pessoa.nome.compareTo(b.pessoa.nome);
        });
    final total = todas.fold<int>(0, (soma, c) => soma + c.cobranca.valor);
    final recebidas = todas.where((c) => c.saldo == 0).length;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        leading: const Icon(Icons.list_alt),
        title: Text('Todas as parcelas (${todas.length})'),
        subtitle: Text(
          '${formatarCentavos(total)} no total · $recebidas recebida(s)',
        ),
        children: [
          for (final c in todas)
            ListTile(
              dense: true,
              selected: c.cobranca.id == item.cobranca.id,
              leading: Icon(
                c.saldo == 0 ? Icons.check_circle : Icons.circle_outlined,
                size: 20,
              ),
              title: Text(
                '${c.parcela.numero}/${c.compra.qtdParcelas} · ${c.pessoa.nome}',
              ),
              subtitle: Text(formatarData(c.cobranca.vencimento)),
              trailing: Text(formatarCentavos(c.cobranca.valor)),
              onTap: c.cobranca.id == item.cobranca.id
                  ? null
                  : () => abrirTela(context, FormularioCobranca(item: c)),
            ),
        ],
      ),
    );
  }
}
