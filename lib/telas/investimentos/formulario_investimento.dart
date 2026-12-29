import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../comum/escolher_data.dart';
import '../comum/campo_conta.dart';
import '../comum/campo_de_valor.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../pessoas/meios_da_pessoa.dart';

class FormularioInvestimento extends ConsumerStatefulWidget {
  const FormularioInvestimento({super.key, this.investimento, this.pessoaId});

  final Investimento? investimento;
  final int? pessoaId;

  @override
  ConsumerState<FormularioInvestimento> createState() =>
      _FormularioInvestimentoState();
}

class _FormularioInvestimentoState
    extends ConsumerState<FormularioInvestimento> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.investimento?.nome);
  late final _instituicao = TextEditingController(
    text: widget.investimento?.instituicao,
  );
  late final _taxa = TextEditingController(
    text: switch (widget.investimento?.taxa) {
      final int taxa => centavosParaCampo(taxa),
      null => '',
    },
  );
  late final _aplicado = TextEditingController();
  late final _atual = TextEditingController(
    text: switch (widget.investimento?.valorAtual) {
      final int centavos => centavosParaCampo(centavos),
      null => '',
    },
  );
  late final _observacao = TextEditingController(
    text: widget.investimento?.observacao,
  );
  late TipoDeInvestimento _tipo =
      widget.investimento?.tipo ?? TipoDeInvestimento.cdb;
  late Indexador _indexador = widget.investimento?.indexador ?? Indexador.cdi;
  late DateTime _aplicadoEm =
      widget.investimento?.aplicadoEm ?? ref.read(hojeProvider);
  late DateTime? _vencimento = widget.investimento?.vencimento;
  late DateTime? _carencia = widget.investimento?.carenciaAte;
  late bool _liquidezDiaria = widget.investimento?.liquidezDiaria ?? false;
  late int? _cor = widget.investimento?.cor;
  int? _contaId;
  late int? _pessoaId = widget.investimento?.pessoaId ?? widget.pessoaId;

  @override
  void dispose() {
    _nome.dispose();
    _instituicao.dispose();
    _taxa.dispose();
    _aplicado.dispose();
    _atual.dispose();
    _observacao.dispose();
    super.dispose();
  }

  String? _opcional(TextEditingController campo) {
    final texto = campo.text.trim();
    return texto.isEmpty ? null : texto;
  }

  bool get _temTaxa => _indexador != Indexador.variavel;

  Future<void> _salvar() {
    final novo = widget.investimento == null;
    return ref
        .read(repositorioProvider)
        .salvarInvestimento(
          InvestimentosCompanion(
            nome: Value(_nome.text.trim()),
            tipo: Value(_tipo),
            instituicao: Value(_opcional(_instituicao)),
            indexador: Value(_indexador),
            taxa: Value(_temTaxa ? lerCentavos(_taxa.text) : null),
            aplicadoEm: Value(_aplicadoEm),
            vencimento: Value(_vencimento),
            carenciaAte: Value(_carencia),
            liquidezDiaria: Value(_liquidezDiaria),
            valorAtual: Value(lerCentavos(_atual.text)),
            atualizadoEm: Value(
              lerCentavos(_atual.text) == null
                  ? null
                  : widget.investimento?.valorAtual == lerCentavos(_atual.text)
                  ? widget.investimento?.atualizadoEm
                  : ref.read(hojeProvider),
            ),
            observacao: Value(_opcional(_observacao)),
            pessoaId: Value(_pessoaId),
            cor: Value(_cor),
          ),
          id: widget.investimento?.id,
          aporteInicial: novo ? lerCentavos(_aplicado.text) : null,
          contaId: _pessoaId == null ? _contaId : null,
        );
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    if (!await confirmarExclusao(
      context,
      'O investimento e seus aportes e resgates saem da lista. O saldo das '
      'contas de onde o dinheiro saiu volta a como se nada tivesse sido '
      'aplicado.',
    )) {
      return;
    }
    await repositorio.excluirInvestimento(widget.investimento!.id);
    navegador.pop();
    // Volta também da tela de detalhes, que não existe mais.
    if (navegador.canPop()) navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    final novo = widget.investimento == null;
    return Formulario(
      titulo: novo ? 'Novo investimento' : 'Editar investimento',
      chave: _chave,
      aoSalvar: _salvar,
      aoExcluir: novo ? null : _excluir,
      campos: [
        DropdownButtonFormField<TipoDeInvestimento>(
          initialValue: _tipo,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Tipo'),
          items: [
            for (final tipo in TipoDeInvestimento.values)
              DropdownMenuItem(value: tipo, child: Text(tipo.rotulo)),
          ],
          onChanged: (tipo) => setState(() {
            // Cofrinho normalmente sai a qualquer hora.
            if (novo && tipo == TipoDeInvestimento.cofrinho) {
              _liquidezDiaria = true;
            }
            _tipo = tipo ?? _tipo;
          }),
        ),
        TextFormField(
          controller: _nome,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: 'Nome',
            hintText: _tipo == TipoDeInvestimento.cofrinho
                ? 'Ex.: Viagem, Reserva de emergência'
                : 'Ex.: CDB Banco X 110% CDI',
          ),
          validator: (texto) => texto!.trim().isEmpty ? 'Informe o nome' : null,
        ),
        TextFormField(
          controller: _instituicao,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Banco ou corretora (opcional)',
          ),
        ),
        DropdownButtonFormField<Indexador>(
          initialValue: _indexador,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Rendimento'),
          items: [
            for (final indexador in Indexador.values)
              DropdownMenuItem(
                value: indexador,
                child: Text(switch (indexador) {
                  Indexador.cdi => 'Percentual do CDI',
                  Indexador.prefixado => 'Prefixado (taxa ao ano)',
                  Indexador.ipca => 'IPCA + taxa ao ano',
                  Indexador.selic => 'Percentual da Selic',
                  Indexador.variavel => 'Variável (ações, fundos)',
                }),
              ),
          ],
          onChanged: (indexador) =>
              setState(() => _indexador = indexador ?? _indexador),
        ),
        if (_temTaxa)
          TextFormField(
            controller: _taxa,
            keyboardType: tecladoDeValor,
            inputFormatters: formatoDeValor,
            decoration: InputDecoration(
              labelText: switch (_indexador) {
                Indexador.cdi => 'Quanto do CDI (%)',
                Indexador.selic => 'Quanto da Selic (%)',
                Indexador.ipca => 'Taxa ao ano acima do IPCA (%)',
                _ => 'Taxa ao ano (%)',
              },
              suffixText: '%',
              helperText: 'Ex.: 110 para 110% do CDI',
            ),
            validator: (texto) =>
                texto!.trim().isNotEmpty && (lerCentavos(texto) ?? 0) <= 0
                ? 'Taxa inválida'
                : null,
          ),
        if (novo)
          TextFormField(
            controller: _aplicado,
            keyboardType: tecladoDeValor,
            inputFormatters: formatoDeValor,
            decoration: const InputDecoration(
              labelText: 'Quanto aplicou',
              prefixText: 'R\$ ',
            ),
            validator: (texto) =>
                (lerCentavos(texto!) ?? 0) <= 0 ? 'Informe o valor' : null,
          ),
        if (novo && _pessoaId == null)
          CampoConta(
            id: _contaId,
            aoMudar: (id) => setState(() => _contaId = id),
            rotulo: 'Saiu de qual conta',
            ajuda: 'Desconta do saldo dessa conta',
          ),
        CampoData(
          rotulo: 'Data da aplicação',
          data: _aplicadoEm,
          aoMudar: (data) => setState(() => _aplicadoEm = data),
        ),
        _DataOpcional(
          rotulo: _tipo == TipoDeInvestimento.cofrinho
              ? 'Data da meta (opcional)'
              : 'Vencimento (opcional)',
          ajuda: _tipo == TipoDeInvestimento.cofrinho
              ? 'O cofrinho continua rendendo depois dela'
              : 'Quando o dinheiro volta de vez',
          data: _vencimento,
          aoMudar: (data) => setState(() => _vencimento = data),
          validator: (data) => data != null && data.isBefore(_aplicadoEm)
              ? 'Antes da aplicação'
              : null,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Liquidez diária'),
          subtitle: const Text('Dá para resgatar a qualquer dia'),
          value: _liquidezDiaria,
          onChanged: (valor) => setState(() => _liquidezDiaria = valor),
        ),
        if (!_liquidezDiaria)
          _DataOpcional(
            rotulo: 'Liberado para resgate em (opcional)',
            ajuda: 'Fim da carência, antes do vencimento',
            data: _carencia,
            aoMudar: (data) => setState(() => _carencia = data),
          ),
        TextFormField(
          controller: _atual,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(
            labelText: 'Quanto vale hoje (opcional)',
            prefixText: 'R\$ ',
            helperText: 'Pelo extrato. Vazio = o app estima pela taxa',
          ),
          validator: (texto) =>
              texto!.trim().isNotEmpty && lerCentavos(texto) == null
              ? 'Valor inválido'
              : null,
        ),
        SeletorDeCor(cor: _cor, aoMudar: (cor) => setState(() => _cor = cor)),
        SeletorDeDono(
          pessoaId: _pessoaId,
          aoMudar: (id) => setState(() => _pessoaId = id),
        ),
      ],
      avancados: [
        TextFormField(
          controller: _observacao,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Observação'),
        ),
      ],
      avancadosAbertos: _observacao.text.trim().isNotEmpty,
    );
  }
}

/// Data que pode ficar vazia: o vencimento de um investimento sem prazo, por
/// exemplo. O [CampoData] da casa sempre exige uma data.
class _DataOpcional extends StatelessWidget {
  const _DataOpcional({
    required this.rotulo,
    required this.data,
    required this.aoMudar,
    this.ajuda,
    this.validator,
  });

  final String rotulo;
  final String? ajuda;
  final DateTime? data;
  final ValueChanged<DateTime?> aoMudar;
  final String? Function(DateTime? data)? validator;

  @override
  Widget build(BuildContext context) => FormField<DateTime>(
    key: ValueKey(data),
    initialValue: data,
    validator: (valor) => validator?.call(valor),
    builder: (campo) => InkWell(
      onTap: () async {
        final escolhida = await escolherData(
          context,
          inicial: data,
          primeira: DateTime(2000),
        );
        if (escolhida != null) aoMudar(escolhida);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: rotulo,
          helperText: ajuda,
          errorText: campo.errorText,
          suffixIcon: data == null
              ? const Icon(Icons.calendar_today)
              : IconButton(
                  tooltip: 'Limpar',
                  onPressed: () => aoMudar(null),
                  icon: const Icon(Icons.close),
                ),
        ),
        child: Text(data == null ? 'Sem data' : formatarData(data!)),
      ),
    ),
  );
}
