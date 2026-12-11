import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../core/documentos.dart';
import '../../dominio/bancos.dart';
import '../comum/campo_de_valor.dart';
import '../../core/dinheiro.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import 'meios_da_pessoa.dart';

class FormularioContaBancaria extends ConsumerStatefulWidget {
  const FormularioContaBancaria({super.key, this.conta, this.pessoaId});

  final ContaBancaria? conta;
  final int? pessoaId;

  @override
  ConsumerState<FormularioContaBancaria> createState() =>
      _FormularioContaBancariaState();
}

class _FormularioContaBancariaState
    extends ConsumerState<FormularioContaBancaria> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.conta?.nome);
  late final _agencia = TextEditingController(text: widget.conta?.agencia);
  late final _numero = TextEditingController(text: widget.conta?.numero);
  late final _documento = TextEditingController(text: widget.conta?.documento);
  late final _saldo = TextEditingController(
    text: switch (widget.conta?.saldoInicial) {
      final int centavos => centavosParaCampo(centavos),
      null => '',
    },
  );
  late String _tipo = widget.conta?.tipo ?? 'corrente';
  late bool _empresa = widget.conta?.empresa ?? false;
  late String? _banco = widget.conta?.banco;
  late int? _cor = widget.conta?.cor;
  late int? _pessoaId = widget.conta?.pessoaId ?? widget.pessoaId;
  late bool _principal = widget.conta?.principal ?? false;

  @override
  void dispose() {
    _nome.dispose();
    _agencia.dispose();
    _numero.dispose();
    _documento.dispose();
    _saldo.dispose();
    super.dispose();
  }

  String? _opcional(TextEditingController campo) {
    final texto = campo.text.trim();
    return texto.isEmpty ? null : texto;
  }

  Future<void> _salvar() => ref
      .read(repositorioProvider)
      .salvarContaBancaria(
        ContasBancariasCompanion(
          nome: Value(_nome.text.trim()),
          banco: Value(_banco),
          agencia: Value(_opcional(_agencia)),
          numero: Value(_opcional(_numero)),
          tipo: Value(_tipo),
          empresa: Value(_empresa),
          documento: Value(
            _empresa && _opcional(_documento) != null
                ? formatarCnpj(_documento.text)
                : null,
          ),
          saldoInicial: Value(lerCentavosComSinal(_saldo.text)),
          // Conta de outra pessoa nunca é a minha principal.
          principal: Value(_pessoaId == null && _principal),
          cor: Value(_cor),
          pessoaId: Value(_pessoaId),
        ),
        id: widget.conta?.id,
      );

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    if (!await confirmarExclusao(
      context,
      'A conta sai da lista. As contas a pagar, entradas e cartões que '
      'apontavam para ela ficam sem conta.',
    )) {
      return;
    }
    await repositorio.excluirContaBancaria(widget.conta!.id);
    navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Formulario(
      titulo: widget.conta == null ? 'Nova conta' : 'Conta bancária',
      chave: _chave,
      aoSalvar: _salvar,
      aoExcluir: widget.conta == null ? null : _excluir,
      campos: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              icon: Icon(Icons.person),
              label: Text('Pessoa física'),
            ),
            ButtonSegment(
              value: true,
              icon: Icon(Icons.business),
              label: Text('Empresa (CNPJ)'),
            ),
          ],
          selected: {_empresa},
          onSelectionChanged: (escolha) =>
              setState(() => _empresa = escolha.single),
        ),
        if (_empresa)
          TextFormField(
            controller: _documento,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'CNPJ (opcional)',
              hintText: '00.000.000/0000-00',
            ),
            validator: (texto) => texto!.trim().isEmpty || cnpjValido(texto)
                ? null
                : 'CNPJ inválido',
          ),
        DropdownButtonFormField<String>(
          initialValue: _banco,
          decoration: const InputDecoration(labelText: 'Banco'),
          items: [
            for (final tipo in tiposDeBanco)
              DropdownMenuItem(
                value: tipo.chave,
                child: Row(
                  spacing: 10,
                  children: [
                    Icon(Icons.circle, size: 14, color: Color(tipo.cor)),
                    Text(tipo.nome),
                  ],
                ),
              ),
          ],
          onChanged: (chave) => setState(() {
            _banco = chave;
            if (_nome.text.trim().isEmpty) {
              _nome.text = tipoDeBanco(chave).nome;
            }
          }),
          validator: (chave) => chave == null ? 'Escolha o banco' : null,
        ),
        TextFormField(
          controller: _nome,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nome da conta',
            hintText: 'Ex.: Nubank da Ana, Poupança',
          ),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe o nome da conta' : null,
        ),
        DropdownButtonFormField<String>(
          initialValue: _tipo,
          decoration: const InputDecoration(labelText: 'Tipo da conta'),
          items: [
            for (final tipo in tiposDeConta.entries)
              DropdownMenuItem(value: tipo.key, child: Text(tipo.value)),
          ],
          onChanged: (tipo) => setState(() => _tipo = tipo ?? 'corrente'),
        ),
        TextFormField(
          controller: _agencia,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(labelText: 'Agência (opcional)'),
        ),
        TextFormField(
          controller: _numero,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(labelText: 'Conta (opcional)'),
        ),
        if (_pessoaId == null)
          TextFormField(
            controller: _saldo,
            keyboardType: tecladoDeValorComSinal,
            inputFormatters: formatoDeValorComSinal,
            decoration: const InputDecoration(
              labelText: 'Saldo de hoje (opcional)',
              prefixText: 'R\$ ',
              helperText: 'O app segue o saldo daqui em diante',
            ),
          ),
        if (_pessoaId == null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Conta principal'),
            subtitle: const Text('Usada quando a conta não é informada'),
            value: _principal,
            onChanged: (valor) => setState(() => _principal = valor),
          ),
        SeletorDeDono(
          pessoaId: _pessoaId,
          aoMudar: (id) => setState(() => _pessoaId = id),
        ),
        SeletorDeCor(cor: _cor, aoMudar: (cor) => setState(() => _cor = cor)),
      ],
    );
  }
}
