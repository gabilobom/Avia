import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../comum/campo_de_valor.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/boleto.dart';
import '../../dominio/codigo.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/parcelamento.dart';
import '../../dominio/pix.dart';
import '../../dominio/recorrencia.dart';
import '../captura/secao_de_anexos.dart';
import '../captura/tela_codigo_de_barras.dart';
import '../captura/tela_leitor.dart';
import '../comum/campo_categoria.dart';
import '../cobrancas/formulario_compra.dart';
import '../comum/campo_conta.dart';
import '../comum/componentes.dart';
import 'pagar_agora.dart';
import '../comum/larguras.dart';

enum _Exclusao { somente, eProximos, todos }

/// Como a conta é paga. Boleto vem primeiro porque é o caso mais comum e o
/// código já preenche valor e vencimento.
enum _Forma {
  boleto('Boleto', Icons.receipt_long),
  pix('Pix', Icons.pix),
  outro('Outro (dinheiro, débito, transferência)', Icons.payments);

  const _Forma(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;
}

class BoletoInicial {
  const BoletoInicial({
    required this.codigo,
    this.descricao,
    this.anexoNome,
    this.anexo,
    this.pix,
  });

  final String? pix;

  final String codigo;
  final String? descricao;
  final String? anexoNome;
  final Uint8List? anexo;
}

class FormularioBoleto extends ConsumerStatefulWidget {
  const FormularioBoleto({super.key, this.item, this.inicial, this.modelo});

  final BoletoDetalhado? modelo;

  final BoletoInicial? inicial;

  final BoletoDetalhado? item;

  @override
  ConsumerState<FormularioBoleto> createState() => _FormularioBoletoState();
}

class _FormularioBoletoState extends ConsumerState<FormularioBoleto> {
  final _chave = GlobalKey<FormState>();
  late final Boleto? _boleto = widget.item?.boleto;
  late final _descricao = TextEditingController(
    text:
        _boleto?.descricao ??
        widget.modelo?.boleto.descricao ??
        widget.inicial?.descricao,
  );
  late final _valor = TextEditingController(
    text: _boleto != null && _boleto.cartaoId != null && !_boleto.valorDigitado
        ? ''
        : switch (_boleto?.valorCentavos ??
              widget.modelo?.boleto.valorCentavos) {
            final int centavos => centavosParaCampo(centavos),
            null => '',
          },
  );
  late final _codigo = TextEditingController(text: widget.item?.codigo);
  late final _pix = TextEditingController(
    text:
        _boleto?.chavePix ??
        switch (widget.modelo?.boleto.chavePix) {
          final String chave when !ehPixCopiaECola(chave) => chave,
          _ => null,
        },
  );
  late DateTime? _vencimento =
      _boleto?.vencimento ??
      switch (widget.modelo?.boleto.vencimento) {
        final DateTime data => mesesDepois(data, 1),
        null => null,
      };
  late String _digitosLidos = apenasDigitos(widget.item?.codigo ?? '');
  late int? _responsavelId =
      _boleto?.responsavelId ?? widget.modelo?.boleto.responsavelId;
  late bool _meuDinheiro =
      (_boleto ?? widget.modelo?.boleto)?.quemArca == QuemArca.eu;
  late int? _categoriaId =
      _boleto?.categoriaId ?? widget.modelo?.boleto.categoriaId;
  late bool _repassado = _boleto?.repasseEm != null;
  late int? _contaId = _boleto?.contaId ?? widget.modelo?.boleto.contaId;
  late final _valorPago = TextEditingController(
    text: switch (_boleto?.valorPago) {
      final int valor => centavosParaCampo(valor),
      null => '',
    },
  );

  /// Valor pago só é guardado quando é diferente do valor da conta: assim o
  /// campo vazio continua significando "pagou o que estava escrito".
  int? _pago() {
    final informado = lerCentavos(_valorPago.text);
    if (informado == null) return null;
    return informado == lerCentavos(_valor.text) ? null : informado;
  }

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    if (inicial == null) return;
    if (inicial.pix case final pix?) {
      _pix.text = pix;
      if (valorDoPixCopiaECola(pix) case final valor?) {
        _valor.text = centavosParaCampo(valor);
      }
    }
    if (inicial.codigo.isEmpty) return;
    _codigo.text = inicial.codigo;
    final lido = lerCodigoBoleto(inicial.codigo, ref.read(hojeProvider));
    _digitosLidos = apenasDigitos(inicial.codigo);
    if (lido?.valorCentavos case final valor?) {
      _valor.text = centavosParaCampo(valor);
    }
    _valorAntesDoCodigo = '';
    _vencimentoAntesDoCodigo = null;
    _vencimento = lido?.vencimento;
    _preenchidoPeloCodigo = lido != null;
  }

  List<AnexoEscolhido> _anexosNovos = const [];

  bool? _repetirEscolhido;
  Frequencia? _frequenciaEscolhida;

  /// Calculados no primeiro build, quando os campos já têm o que veio da
  /// conta aberta ou do que foi lido.
  late final bool _temCodigoEPix =
      _codigo.text.trim().isNotEmpty && _pix.text.trim().isNotEmpty;
  late _Forma _forma = _codigo.text.trim().isNotEmpty
      ? _Forma.boleto
      : _pix.text.trim().isNotEmpty
      ? _Forma.pix
      : _boleto == null
      ? _Forma.boleto
      : _Forma.outro;

  /// Conta com código e Pix guardados mostra os dois: esconder um deles
  /// apagaria o que a pessoa já tinha.
  bool get _mostraCodigo => _forma == _Forma.boleto;
  bool get _mostraPix => _forma == _Forma.pix || _temCodigoEPix;

  final _vezes = TextEditingController();

  int? get _quantasVezes => _repetir ? int.tryParse(_vezes.text) : null;

  String _ajudaDasVezes() {
    final vezes = _quantasVezes;
    final comeco = _vencimento;
    if (vezes == null || vezes < 2 || vezes > maximoDeRepeticoes) {
      return 'Vazio = sem fim: as próximas entram sozinhas perto da data';
    }
    if (comeco == null) return 'As $vezes contas entram de uma vez';
    final ultima = dataDaOcorrencia(
      _frequencia,
      proximasOcorrencias(
        _frequencia,
        chaveDaOcorrencia(_frequencia, comeco),
        vezes - 1,
      ).last,
      comeco.day,
    );
    return 'As $vezes contas entram de uma vez, até ${formatarData(ultima)}';
  }

  /// "3ª de 10" na repetição com fim, que já nasceu inteira.
  String? _textoDaSerie() {
    final serie = _recorrencia;
    if (serie == null || serie.ativa || _repetir) return null;
    final datas = [
      for (final item
          in ref.read(boletosProvider).value ?? const <BoletoDetalhado>[])
        if (item.boleto.recorrenciaId == serie.id) item.boleto.vencimento,
    ]..sort();
    if (datas.length < 2) return null;
    return '${datas.indexOf(_boleto!.vencimento) + 1}ª de ${datas.length} '
        'desta repetição (${serie.frequencia.rotulo.toLowerCase()})';
  }

  late String? _mesDoOrcamento = _boleto?.mesDoOrcamento;

  /// O mês da conta e o do pagamento. Um só quando são o mesmo: aí não há o
  /// que escolher.
  List<String> get _mesesDoOrcamento {
    final boleto = _boleto;
    final pagoEm = boleto?.pagoEm;
    if (boleto == null || pagoEm == null) return const [];
    return {
      if (boleto.cartaoId != null && boleto.competencia != null)
        boleto.competencia!
      else
        competenciaDe(_vencimento ?? boleto.vencimento),
      competenciaDe(pagoEm),
      ?_mesDoOrcamento,
    }.toList();
  }

  static String _nomeDoMes(String competencia) {
    final mes = DateTime.parse('$competencia-01');
    return '${nomeDoMes(mes)} de ${mes.year}';
  }

  /// Há contas em aberto depois desta na mesma repetição, e o que mudou nesta
  /// pode valer para elas também.
  Future<bool> _perguntarSobreAsProximas() async {
    final boleto = _boleto;
    if (boleto == null || boleto.recorrenciaId == null) return false;
    final mudou =
        boleto.descricao != _descricao.text.trim() ||
        boleto.valorCentavos != lerCentavos(_valor.text) ||
        boleto.responsavelId != _responsavelId ||
        boleto.categoriaId != _categoriaId ||
        boleto.quemArca != (_meuDinheiro ? QuemArca.eu : QuemArca.familia) ||
        boleto.contaId != (_meuDinheiro ? _contaId : null);
    final proximas =
        (ref.read(boletosProvider).value ?? const <BoletoDetalhado>[])
            .where(
              (b) =>
                  b.boleto.recorrenciaId == boleto.recorrenciaId &&
                  b.boleto.pagoEm == null &&
                  b.boleto.vencimento.isAfter(boleto.vencimento),
            )
            .length;
    if (!mudou || proximas == 0) return false;
    return await showDialog<bool>(
          context: context,
          builder: (dialogo) => AlertDialog(
            title: const Text('Mudar também as próximas?'),
            content: Text(
              proximas == 1
                  ? 'Há mais uma conta em aberto nesta repetição. A data dela '
                        'não muda.'
                  : 'Há mais $proximas contas em aberto nesta repetição. As '
                        'datas não mudam.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogo, false),
                child: const Text('Só esta'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogo, true),
                child: const Text('Esta e as próximas'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Frequencia get _frequencia =>
      _frequenciaEscolhida ?? _recorrencia?.frequencia ?? Frequencia.mensal;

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
    _pix.dispose();
    _valorPago.dispose();
    _vezes.dispose();
    super.dispose();
  }

  CodigoBoleto? get _lido =>
      lerCodigoBoleto(_codigo.text, ref.read(hojeProvider));

  bool _preenchidoPeloCodigo = false;
  late String _valorAntesDoCodigo = _valor.text;
  late DateTime? _vencimentoAntesDoCodigo = _vencimento;

  void _aoMudarCodigo(String texto) {
    final digitos = apenasDigitos(texto);
    if (digitos == _digitosLidos) return;
    final apagando = digitos.length < _digitosLidos.length;
    _digitosLidos = digitos;
    final lido = apagando ? null : _lido;
    setState(() {
      if (lido == null) {
        if (_preenchidoPeloCodigo) {
          _valor.text = _valorAntesDoCodigo;
          _vencimento = _vencimentoAntesDoCodigo;
          _preenchidoPeloCodigo = false;
        }
        return;
      }
      if (!_preenchidoPeloCodigo) {
        _valorAntesDoCodigo = _valor.text;
        _vencimentoAntesDoCodigo = _vencimento;
      }
      if (lido.valorCentavos case final valor?) {
        _valor.text = centavosParaCampo(valor);
      }
      _vencimento = lido.vencimento ?? _vencimento;
      _preenchidoPeloCodigo = true;
    });
  }

  void _aoMudarPix(String texto) {
    final valor = valorDoPixCopiaECola(texto);
    if (valor == null || _valor.text.trim().isNotEmpty) return;
    setState(() => _valor.text = centavosParaCampo(valor));
  }

  Future<void> _copiarPix() async {
    final mensageiro = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: _pix.text.trim()));
    mensageiro.showSnackBar(const SnackBar(content: Text('Pix copiado')));
  }

  Future<void> _lerComCamera() async {
    final lido = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const TelaLeitor()));
    if (lido == null || !mounted) return;
    _codigo.text = lido;
    _aoMudarCodigo(lido);
  }

  Future<bool> _confirmarCodigo() async {
    if (!_mostraCodigo || _codigo.text.trim().isEmpty || _lido != null) {
      return true;
    }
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

  Future<void> _salvar() async {
    final proximas = await _perguntarSobreAsProximas();
    final digitos = _mostraCodigo ? apenasDigitos(_codigo.text) : '';
    final lido = _mostraCodigo ? _lido : null;
    final ehBarras = digitos.length == tamanhoCodigoBarras;
    final barras = lido?.codigoBarras ?? (ehBarras ? digitos : null);
    final linha =
        lido?.linhaDigitavel ?? (digitos.isEmpty || ehBarras ? null : digitos);
    final pix = !_mostraPix || _pix.text.trim().isEmpty
        ? null
        : _pix.text.trim();
    final mudouCodigo = (linha ?? barras ?? pix) != widget.item?.paraPagar;
    final valor = lerCentavos(_valor.text);
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    await repositorio
        .salvarBoleto(
          BoletosCompanion(
            descricao: Value(_descricao.text.trim()),
            valorCentavos: Value(valor),
            vencimento: Value(_vencimento!),
            codigoBarras: Value(barras),
            linhaDigitavel: Value(linha),
            chavePix: Value(pix),
            valorDigitado: Value(_boleto?.cartaoId != null && valor != null),
            enviadoEm: mudouCodigo ? const Value(null) : const Value.absent(),
            responsavelId: Value(_responsavelId),
            categoriaId: Value(_categoriaId),
            repasseEm: Value(
              _meuDinheiro && _repassado ? _boleto?.repasseEm ?? hoje : null,
            ),
            quemArca: Value(_meuDinheiro ? QuemArca.eu : QuemArca.familia),
            contaId: Value(_meuDinheiro ? _contaId : null),
            valorPago: Value(
              _meuDinheiro && _boleto?.pagoEm != null ? _pago() : null,
            ),
            mesDoOrcamento: Value(
              _meuDinheiro && _mesesDoOrcamento.length > 1
                  ? _mesDoOrcamento
                  : null,
            ),
          ),
          id: _boleto?.id,
          repetirTodoMes:
              _repetirEscolhido ??
              ((_recorrencia?.ativa ?? false) ? true : null),
          hoje: hoje,
          frequencia: _frequencia,
          vezes: _quantasVezes,
        )
        .then((id) async {
          if (proximas) await repositorio.atualizarProximosBoletos(id);
          final inicial = widget.inicial;
          if (inicial?.anexo case final dados?) {
            await repositorio.anexar(
              boletoId: id,
              tipo: TipoDeAnexo.documento,
              nome: inicial!.anexoNome ?? 'boleto.pdf',
              dados: dados,
            );
          }
          for (final anexo in _anexosNovos) {
            await repositorio.anexar(
              boletoId: id,
              tipo: anexo.tipo,
              nome: anexo.nome,
              dados: anexo.dados,
            );
          }
          await repositorio.gerarRecorrencias(hoje);
        });
  }

  Future<void> _excluir() async {
    final navegador = Navigator.of(context);
    final repositorio = ref.read(repositorioProvider);
    final recorrencia = _recorrencia;
    final escolha = await showDialog<_Exclusao>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Excluir?'),
        content: Text(
          recorrencia != null
              ? 'Este boleto faz parte de uma repetição.'
              : 'O boleto será apagado.',
        ),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo),
            child: const Text('Cancelar'),
          ),
          if (recorrencia != null) ...[
            TextButton(
              onPressed: () => Navigator.pop(dialogo, _Exclusao.todos),
              child: const Text('Todos da repetição'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogo, _Exclusao.eProximos),
              child: const Text('Este e os próximos'),
            ),
          ],
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, _Exclusao.somente),
            child: Text(recorrencia != null ? 'Só este' : 'Excluir'),
          ),
        ],
      ),
    );
    switch (escolha) {
      case null:
        return;
      case _Exclusao.somente:
        await repositorio.excluirBoleto(_boleto!.id);
      case _Exclusao.eProximos:
        await repositorio.excluirSerie(
          recorrencia!.id,
          aPartirDe: _boleto!.vencimento,
        );
      case _Exclusao.todos:
        await repositorio.excluirSerie(recorrencia!.id);
    }
    navegador.pop();
  }

  /// Já tem algo nos detalhes: aí eles abrem junto com a tela, porque
  /// esconder o que a pessoa escreveu é pior que mostrar tudo.
  bool get _temAvancado => _contaId != null || _repassado;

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
      aoExcluir: _boleto == null || _boleto.cartaoId != null ? null : _excluir,
      campos: [
        if (widget.item case final item? when podePagarAgora(item))
          FilledButton.icon(
            onPressed: () => pagarAgora(context, ref, item),
            icon: Icon(item.ehPix ? Icons.pix : Icons.payments),
            label: const Text('Pagar agora'),
          ),
        DropdownButtonFormField<_Forma>(
          key: ValueKey(_forma),
          initialValue: _forma,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Forma de pagamento'),
          items: [
            for (final forma in _Forma.values)
              DropdownMenuItem(
                value: forma,
                child: Row(
                  spacing: 12,
                  children: [
                    Icon(forma.icone, size: 20),
                    Flexible(
                      child: Text(
                        forma.rotulo,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (forma) => setState(() => _forma = forma ?? _forma),
        ),
        if (_mostraCodigo)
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
              prefixIcon: IconButton(
                tooltip: 'Ler com a câmera',
                onPressed: _lerComCamera,
                icon: const Icon(Icons.photo_camera),
              ),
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
        if (_mostraCodigo)
          if (_lido case final lido?)
            OutlinedButton.icon(
              onPressed: () => abrirTela(
                context,
                TelaCodigoDeBarras(codigoBarras: lido.codigoBarras),
              ),
              icon: const Icon(Icons.view_week),
              label: const Text('Mostrar código de barras'),
            ),
        if (_mostraPix)
          TextFormField(
            controller: _pix,
            minLines: 1,
            maxLines: 3,
            onChanged: _aoMudarPix,
            decoration: InputDecoration(
              labelText: 'Chave Pix ou Pix copia e cola',
              helperText: 'O aviso do vencimento traz o botão Copiar Pix',
              helperMaxLines: 2,
              prefixIcon: const Icon(Icons.pix),
              suffixIcon: IconButton(
                tooltip: 'Copiar Pix',
                onPressed: _copiarPix,
                icon: const Icon(Icons.copy),
              ),
            ),
            validator: (texto) => validarPixDePagamento(texto!),
          ),
        if (_mostraPix)
          if (pessoas.where((p) => p.chavePix != null && !p.ehEu).toList()
              case final comPix when comPix.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: espacoEntreLinhas(context),
              children: [
                for (final pessoa in comPix)
                  ActionChip(
                    avatar: const Icon(Icons.pix, size: 18),
                    label: Text('Pix de ${pessoa.nome}'),
                    onPressed: () =>
                        setState(() => _pix.text = pessoa.chavePix!),
                  ),
              ],
            ),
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
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: InputDecoration(
            labelText: 'Valor (opcional)',
            prefixText: 'R\$ ',
            helperText: _boleto?.cartaoId == null
                ? null
                : 'Vazio = soma das compras do cartão',
            helperMaxLines: 2,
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
        if (_boleto?.cartaoId == null) ...[
          DropdownButtonFormField<Frequencia?>(
            key: ValueKey((_repetir, _frequencia)),
            initialValue: _repetir ? _frequencia : null,
            decoration: InputDecoration(
              labelText: 'Repetir',
              helperText: _textoDaSerie(),
              helperMaxLines: 2,
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Não repete')),
              for (final frequencia in Frequencia.values)
                DropdownMenuItem(
                  value: frequencia,
                  child: Text(frequencia.rotulo),
                ),
            ],
            onChanged: (frequencia) => setState(() {
              _repetirEscolhido = frequencia != null;
              if (frequencia != null) _frequenciaEscolhida = frequencia;
            }),
          ),
          if (_repetir)
            TextFormField(
              controller: _vezes,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Quantas vezes, contando esta (opcional)',
                helperText: _ajudaDasVezes(),
                helperMaxLines: 2,
              ),
              onChanged: (_) => setState(() {}),
              validator: (texto) {
                if (texto!.isEmpty) return null;
                final vezes = int.tryParse(texto) ?? 0;
                return vezes < 2 || vezes > maximoDeRepeticoes
                    ? 'De 2 a $maximoDeRepeticoes'
                    : null;
              },
            ),
        ],
        CampoCategoria(
          id: _categoriaId,
          aoMudar: (id) => setState(() => _categoriaId = id),
        ),
        DropdownButtonFormField<int?>(
          key: ValueKey(pessoas.length),
          initialValue: pessoas.any((p) => p.id == _responsavelId)
              ? _responsavelId
              : null,
          decoration: InputDecoration(
            labelText: 'Quem vai pagar',
            helperMaxLines: 3,
            helperText: switch (pessoas
                .where((p) => p.id == _responsavelId && !p.ehEu)
                .firstOrNull) {
              null => null,
              Pessoa(:final nome, :final email?) when email.isNotEmpty =>
                'Aparece no Avia! de $nome ($email)',
              Pessoa(:final nome) =>
                'Para aparecer no Avia! de $nome, preencha o e-mail do '
                    'cadastro em Pessoas',
            },
          ),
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
          title: const Text('Sai do meu dinheiro'),
          value: _meuDinheiro,
          onChanged: (valor) => setState(() => _meuDinheiro = valor),
        ),
        if (_meuDinheiro && _boleto?.pagoEm != null)
          TextFormField(
            controller: _valorPago,
            keyboardType: tecladoDeValor,
            inputFormatters: formatoDeValor,
            decoration: const InputDecoration(
              labelText: 'Valor pago (se foi diferente)',
              helperText:
                  'Com multa, juros ou desconto. Vazio = valor da conta',
              prefixText: 'R\$ ',
            ),
            validator: (texto) =>
                texto!.trim().isNotEmpty && (lerCentavos(texto) ?? 0) <= 0
                ? 'Valor inválido'
                : null,
          ),
        if (_meuDinheiro && _mesesDoOrcamento.length > 1)
          DropdownButtonFormField<String>(
            key: ValueKey((_mesesDoOrcamento.join(), _mesDoOrcamento)),
            initialValue: _mesDoOrcamento ?? _mesesDoOrcamento.first,
            decoration: const InputDecoration(
              labelText: 'Sai do orçamento de',
              helperText: 'O mês em que a conta pesa na sobra e nos gastos',
            ),
            items: [
              for (final mes in _mesesDoOrcamento)
                DropdownMenuItem(value: mes, child: Text(_nomeDoMes(mes))),
            ],
            onChanged: (mes) => setState(
              () =>
                  _mesDoOrcamento = mes == _mesesDoOrcamento.first ? null : mes,
            ),
          ),
        // Conta debitada no cartão não é boleto: vira compra, para entrar na
        // fatura em vez de virar uma segunda conta a pagar.
        if (_boleto == null &&
            (ref.watch(cartoesProvider).value ?? const []).any(
              (c) => c.pessoaId == null,
            ))
          OutlinedButton.icon(
            onPressed: () => abrirTela(
              context,
              FormularioCompra(
                descricaoInicial: _descricao.text.trim().isEmpty
                    ? null
                    : _descricao.text.trim(),
                valorInicial: lerCentavos(_valor.text),
                mensalInicial: _repetir && _frequencia == Frequencia.mensal,
              ),
            ),
            icon: const Icon(Icons.credit_card),
            label: const Text('É no cartão: lançar como compra'),
          ),
        if (_boleto case final boleto?)
          SecaoDeAnexos(boletoId: boleto.id)
        else
          AnexosDaContaNova(
            anexos: _anexosNovos,
            aoMudar: (anexos) => setState(() => _anexosNovos = anexos),
          ),
      ],
      // A conta fica recolhida: a maior parte das contas é só forma de
      // pagamento, nome, valor e data.
      avancadosAbertos: _temAvancado,
      avancados: [
        if (_meuDinheiro)
          CampoConta(
            id: _contaId,
            aoMudar: (id) => setState(() => _contaId = id),
            ajuda: 'Desconta do saldo dessa conta quando a conta é paga',
          ),
        if (_meuDinheiro &&
            pessoas.any((p) => p.id == _responsavelId && !p.ehEu))
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Já passei o dinheiro'),
            value: _repassado,
            onChanged: (valor) => setState(() => _repassado = valor),
          ),
        if (widget.item case final item? when !item.ehFatura)
          OutlinedButton.icon(
            onPressed: () => abrirTela(context, FormularioBoleto(modelo: item)),
            icon: const Icon(Icons.copy_all),
            label: const Text('Duplicar para o próximo mês'),
          ),
      ],
    );
  }
}
