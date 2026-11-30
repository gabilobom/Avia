import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/parcelamento.dart';
import '../../dominio/rateio.dart';
import '../comum/componentes.dart';
import 'campo_cotas.dart';

class FormularioGasto extends ConsumerStatefulWidget {
  const FormularioGasto({
    super.key,
    required this.grupoId,
    required this.membros,
  });

  final int grupoId;
  final List<Cota> membros;

  @override
  ConsumerState<FormularioGasto> createState() => _FormularioGastoState();
}

class _FormularioGastoState extends ConsumerState<FormularioGasto> {
  final _chave = GlobalKey<FormState>();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  final _parcelas = TextEditingController(text: '1');
  late final _cotas = <int, int>{
    for (final membro in widget.membros) membro.pessoaId: membro.pessoas,
  };
  late DateTime? _data = ref.read(hojeProvider);
  DateTime? _vencimento;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    _parcelas.dispose();
    super.dispose();
  }

  int? get _quantidade {
    final numero = int.tryParse(_parcelas.text.trim());
    return numero != null && numero >= 1 && numero <= maximoDeParcelas
        ? numero
        : null;
  }

  List<Parte>? _rateio(int minhaId) {
    final total = lerCentavos(_valor.text) ?? 0;
    if (total <= 0 || _cotas.isEmpty) return null;
    return ratearPorCotas(
      total: total,
      minhaId: minhaId,
      cotas: [
        for (final e in _cotas.entries)
          Cota(pessoaId: e.key, pessoas: e.value),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final todas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
    final minhaId = todas.where((p) => p.ehEu).firstOrNull?.id ?? -1;
    final pessoas = todas
        .where((p) => widget.membros.any((m) => m.pessoaId == p.id))
        .toList();
    final rateio = _rateio(minhaId);
    final cobrar = rateio
        ?.where((p) => p.pessoaId != minhaId && p.valor > 0)
        .toList();

    return Formulario(
      titulo: 'Novo gasto',
      chave: _chave,
      aoSalvar: () => ref
          .read(repositorioProvider)
          .criarCompra(
            DadosCompra(
              descricao: _descricao.text.trim(),
              valorTotal: lerCentavos(_valor.text)!,
              quantidade: _quantidade!,
              dataCompra: _data!,
              primeiroVencimento: _vencimento!,
              partes: cobrar!,
              grupoId: widget.grupoId,
            ),
          ),
      campos: [
        TextFormField(
          controller: _descricao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Gasto (ex.: Hospedagem)',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe o gasto' : null,
        ),
        TextFormField(
          controller: _valor,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Valor total que paguei',
            prefixText: 'R\$ ',
          ),
          onChanged: (_) => setState(() {}),
          validator: (texto) =>
              (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe um valor' : null,
        ),
        TextFormField(
          controller: _parcelas,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Parcelas'),
          validator: (_) =>
              _quantidade == null ? 'De 1 a $maximoDeParcelas' : null,
        ),
        CampoData(
          rotulo: 'Data do gasto',
          data: _data,
          aoMudar: (data) => setState(() => _data = data),
        ),
        CampoData(
          rotulo: 'Receber até',
          data: _vencimento,
          aoMudar: (data) => setState(() => _vencimento = data),
        ),
        FormField<void>(
          validator: (_) => (_rateio(minhaId) ?? const <Parte>[]).any(
                (p) => p.pessoaId != minhaId && p.valor > 0,
              )
              ? null
              : 'Inclua alguém para cobrar',
          builder: (campo) => InputDecorator(
            decoration: InputDecoration(
              labelText: 'Quem divide este gasto',
              errorText: campo.errorText,
            ),
            child: CampoCotas(
              pessoas: pessoas,
              cotas: _cotas,
              aoMudar: () => setState(() {}),
            ),
          ),
        ),
        if (rateio != null)
          Card(
            child: Column(
              children: [
                for (final parte in rateio)
                  ListTile(
                    dense: true,
                    title: Text(
                      parte.pessoaId == minhaId
                          ? 'Minha parte'
                          : todas
                                    .where((p) => p.id == parte.pessoaId)
                                    .firstOrNull
                                    ?.nome ??
                                '',
                    ),
                    trailing: Text(formatarCentavos(parte.valor)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
