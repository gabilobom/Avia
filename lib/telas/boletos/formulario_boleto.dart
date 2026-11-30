import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/boleto.dart';
import '../../dominio/codigo.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';

enum _Exclusao { somente, eParar }

class FormularioBoleto extends ConsumerStatefulWidget {
  const FormularioBoleto({super.key, this.item});

  final BoletoDetalhado? item;

  @override
  ConsumerState<FormularioBoleto> createState() => _FormularioBoletoState();
}

class _FormularioBoletoState extends ConsumerState<FormularioBoleto> {
  final _chave = GlobalKey<FormState>();
  late final Boleto? _boleto = widget.item?.boleto;
  late final _descricao = TextEditingController(text: _boleto?.descricao);
  late final _valor = TextEditingController(
    text: switch (_boleto?.valorCentavos) {
      final int centavos => centavosParaCampo(centavos),
      null => '',
    },
  );
  late final _codigo = TextEditingController(text: widget.item?.codigo);
  late DateTime? _vencimento = _boleto?.vencimento;
  late String _digitosLidos = apenasDigitos(widget.item?.codigo ?? '');
  late int? _responsavelId = _boleto?.responsavelId;
  late bool _meuDinheiro = _boleto?.quemArca == QuemArca.eu;
  bool? _repetirEscolhido;

  Recorrencia? get _recorrencia =>
      (ref.read(recorrenciasProvider).value ?? const <Recorrencia>[])
          .where((r) => r.id == _boleto?.recorrenciaId)
          .firstOrNull;

  bool get _repetir => _repetirEscolhido ?? _recorrencia?.ativa ?? false;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    _codigo.dispose();
    super.dispose();
  }

  CodigoBoleto? get _lido =>
      lerCodigoBoleto(_codigo.text, ref.read(hojeProvider));

  void _aoMudarCodigo(String texto) {
    final digitos = apenasDigitos(texto);
    if (digitos == _digitosLidos) return;
    _digitosLidos = digitos;
    final lido = _lido;
    setState(() {
      if (lido?.valorCentavos case final valor?) {
        _valor.text = centavosParaCampo(valor);
      }
      _vencimento = lido?.vencimento ?? _vencimento;
    });
  }

  Future<bool> _confirmarCodigo() async {
    if (_codigo.text.trim().isEmpty || _lido != null) return true;
    final salvar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Confira o código'),
        content: const Text(
          'Os dígitos verificadores não conferem. Pode haver erro de '
          'digitação.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Salvar mesmo assim'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Corrigir'),
          ),
        ],
      ),
    );
    return salvar ?? false;
  }

  Future<void> _salvar() {
    final digitos = apenasDigitos(_codigo.text);
    final lido = _lido;
    final ehBarras = digitos.length == tamanhoCodigoBarras;
    final barras = lido?.codigoBarras ?? (ehBarras ? digitos : null);
    final linha =
        lido?.linhaDigitavel ?? (digitos.isEmpty || ehBarras ? null : digitos);
    final mudouCodigo = (linha ?? barras) != widget.item?.codigo;
    final valor = lerCentavos(_valor.text);
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    return repositorio
        .salvarBoleto(
          BoletosCompanion(
            descricao: Value(_descricao.text.trim()),
            valorCentavos: Value(valor),
            vencimento: Value(_vencimento!),
            codigoBarras: Value(barras),
            linhaDigitavel: Value(linha),
            enviadoEm: mudouCodigo ? const Value(null) : const Value.absent(),
            responsavelId: Value(_responsavelId),
            quemArca: Value(_meuDinheiro ? QuemArca.eu : QuemArca.familia),
          ),
          id: _boleto?.id,
          repetirTodoMes:
              _repetirEscolhido ??
              ((_recorrencia?.ativa ?? false) ? true : null),
          hoje: hoje,
        )
        .then((_) => repositorio.gerarRecorrencias(hoje));
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    final recorrencia = _recorrencia;
    final repete = recorrencia?.ativa ?? false;
    final escolha = await showDialog<_Exclusao>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Excluir?'),
        content: Text(
          repete ? 'Este boleto se repete todo mês.' : 'O boleto será apagado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo),
            child: const Text('Cancelar'),
          ),
          if (repete)
            TextButton(
              onPressed: () => Navigator.pop(dialogo, _Exclusao.eParar),
              child: const Text('Excluir e parar'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, _Exclusao.somente),
            child: Text(repete ? 'Só este' : 'Excluir'),
          ),
        ],
      ),
    );
    if (escolha == null) return;
    if (escolha == _Exclusao.eParar) {
      await repositorio.pararRepeticao(recorrencia!.id);
    }
    await repositorio.excluirBoleto(_boleto!.id);
    navegador.pop();
  }

  Future<void> _copiarCodigo() async {
    final mensageiro = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: apenasDigitos(_codigo.text)));
    mensageiro.showSnackBar(const SnackBar(content: Text('Código copiado')));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(recorrenciasProvider);
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.ativo || p.id == _responsavelId)
        .toList();

    return Formulario(
      titulo: _boleto == null ? 'Novo boleto' : 'Boleto',
      chave: _chave,
      antesDeSalvar: _confirmarCodigo,
      aoSalvar: _salvar,
      aoExcluir: _boleto == null ? null : _excluir,
      campos: [
        TextFormField(
          controller: _descricao,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Conta'),
          validator: (texto) =>
              texto!.trim().isEmpty ? 'Informe o nome da conta' : null,
        ),
        TextFormField(
          controller: _valor,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Valor (opcional)',
            prefixText: 'R\$ ',
          ),
          validator: (texto) =>
              texto!.trim().isNotEmpty && lerCentavos(texto) == null
              ? 'Valor inválido'
              : null,
        ),
        CampoData(
          rotulo: 'Vencimento',
          data: _vencimento,
          aoMudar: (data) => setState(() => _vencimento = data),
        ),
        TextFormField(
          controller: _codigo,
          keyboardType: TextInputType.number,
          minLines: 1,
          maxLines: 3,
          onChanged: _aoMudarCodigo,
          decoration: InputDecoration(
            labelText: 'Código de barras ou linha digitável',
            helperText: _lido == null
                ? 'Pode deixar em branco e preencher depois'
                : 'Código conferido. Revise valor e vencimento.',
            helperMaxLines: 2,
            suffixIcon: IconButton(
              tooltip: 'Copiar código',
              onPressed: _copiarCodigo,
              icon: const Icon(Icons.copy),
            ),
          ),
          validator: (texto) {
            final digitos = apenasDigitos(texto!);
            if (texto.trim().isEmpty || codigoTemTamanhoValido(digitos)) {
              return null;
            }
            return 'Tem ${digitos.length} dígitos. Use 44, 47 ou 48.';
          },
        ),
        DropdownButtonFormField<int?>(
          key: ValueKey(pessoas.length),
          initialValue: pessoas.any((p) => p.id == _responsavelId)
              ? _responsavelId
              : null,
          decoration: const InputDecoration(labelText: 'Quem vai pagar'),
          items: [
            const DropdownMenuItem(value: null, child: Text('A definir')),
            for (final pessoa in pessoas)
              DropdownMenuItem(value: pessoa.id, child: Text(pessoa.nome)),
          ],
          onChanged: (id) => setState(() {
            _responsavelId = id;
            _meuDinheiro = pessoas.any((p) => p.id == id && p.ehEu);
          }),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Repetir todo mês'),
          subtitle: const Text('Cria o próximo já como falta o código'),
          value: _repetir,
          onChanged: (valor) => setState(() => _repetirEscolhido = valor),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Sai do meu dinheiro'),
          value: _meuDinheiro,
          onChanged: (valor) => setState(() => _meuDinheiro = valor),
        ),
      ],
    );
  }
}
