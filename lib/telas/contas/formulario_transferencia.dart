import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../comum/campo_conta.dart';
import '../comum/campo_de_valor.dart';
import '../comum/componentes.dart';

/// Dinheiro que anda entre contas minhas. Não é gasto nem entrada: só tira de
/// uma conta e põe na outra, para o saldo das duas continuar verdadeiro.
class FormularioTransferencia extends ConsumerStatefulWidget {
  const FormularioTransferencia({super.key, this.transferencia});

  final TransferenciaDeConta? transferencia;

  @override
  ConsumerState<FormularioTransferencia> createState() =>
      _FormularioTransferenciaState();
}

class _FormularioTransferenciaState
    extends ConsumerState<FormularioTransferencia> {
  final _chave = GlobalKey<FormState>();
  late final _valor = TextEditingController(
    text: switch (widget.transferencia?.valor) {
      final int valor => centavosParaCampo(valor),
      null => '',
    },
  );
  late final _observacao = TextEditingController(
    text: widget.transferencia?.observacao ?? '',
  );
  late int? _de = widget.transferencia?.deContaId;
  late int? _para = widget.transferencia?.paraContaId;
  late DateTime? _data = widget.transferencia?.data ?? ref.read(hojeProvider);

  @override
  void dispose() {
    _valor.dispose();
    _observacao.dispose();
    super.dispose();
  }

  List<ContaBancaria> get _minhasContas => [
    for (final conta
        in ref.watch(contasBancariasProvider).value ?? const <ContaBancaria>[])
      if (conta.pessoaId == null) conta,
  ];

  @override
  Widget build(BuildContext context) {
    final transferencia = widget.transferencia;
    return Formulario(
      titulo: transferencia == null ? 'Nova transferência' : 'Transferência',
      chave: _chave,
      aoSalvar: () => ref
          .read(repositorioProvider)
          .salvarTransferencia(
            id: transferencia?.id,
            deContaId: _de,
            paraContaId: _para,
            valor: lerCentavos(_valor.text)!,
            data: _data!,
            observacao: _observacao.text.trim().isEmpty
                ? null
                : _observacao.text.trim(),
          ),
      aoExcluir: transferencia == null
          ? null
          : () async {
              final navegador = Navigator.of(context);
              final repositorio = ref.read(repositorioProvider);
              if (!await confirmarExclusao(
                context,
                'A transferência será apagada e o saldo das duas contas '
                'volta a como estava.',
              )) {
                return;
              }
              await repositorio.excluirTransferencia(transferencia.id);
              navegador.pop();
            },
      campos: [
        // Sem duas contas minhas não há transferência possível: melhor dizer
        // isso do que mostrar um formulário que nunca salva.
        if (_minhasContas.length < 2)
          Text(
            'Transferência é entre duas contas suas. Cadastre as contas em '
            'Pessoas para usar esta tela.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        TextFormField(
          controller: _valor,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(
            labelText: 'Valor',
            prefixText: 'R\$ ',
          ),
          validator: (texto) =>
              (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe um valor' : null,
        ),
        CampoConta(
          id: _de,
          rotulo: 'De qual conta',
          vazio: 'Escolha',
          aoMudar: (id) => setState(() => _de = id),
        ),
        CampoConta(
          id: _para,
          rotulo: 'Para qual conta',
          vazio: 'Escolha',
          aoMudar: (id) => setState(() => _para = id),
        ),
        FormField<void>(
          validator: (_) {
            if (_de == null || _para == null) return 'Escolha as duas contas';
            if (_de == _para) return 'As duas contas são a mesma';
            return null;
          },
          builder: (estado) => estado.hasError
              ? Text(
                  estado.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                )
              : const SizedBox.shrink(),
        ),
        CampoData(
          rotulo: 'Data',
          data: _data,
          aoMudar: (data) => setState(() => _data = data),
        ),
        TextFormField(
          controller: _observacao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Observação (opcional)'),
        ),
      ],
    );
  }
}
