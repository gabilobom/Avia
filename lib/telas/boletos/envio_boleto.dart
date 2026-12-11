import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/situacao.dart';
import '../comum/whatsapp.dart';

void abrirEnvioDeBoleto(BuildContext context, BoletoDetalhado item) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _EnvioBoleto(item),
  );
}

class _EnvioBoleto extends ConsumerWidget {
  const _EnvioBoleto(this.item);

  final BoletoDetalhado item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final responsavel = item.responsavel;
    final telefone = responsavel == null || responsavel.ehEu
        ? null
        : responsavel.telefone;

    Future<void> enviarCodigo() async {
      final repositorio = ref.read(repositorioProvider);
      final navegador = Navigator.of(context);
      final abriu = await enviarNoWhatsApp(
        context,
        ref,
        item.paraPagar!,
        telefone: telefone,
      );
      if (!abriu || !context.mounted) return;
      if (!await perguntarSeEnviou(context)) return;
      await repositorio.marcarBoletoEnviado(item.boleto.id, DateTime.now());
      navegador.pop();
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              telefone == null
                  ? 'Você escolhe a conversa no WhatsApp.'
                  : 'Enviar para ${responsavel!.nome}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(mensagemDoBoleto(item)),
            if (!item.ehPix && !codigoConferido(item.codigo!))
              Text(
                'Código não conferido: os dígitos verificadores não batem. '
                'Compare com o boleto antes de enviar.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            OutlinedButton.icon(
              onPressed: () => enviarNoWhatsApp(
                context,
                ref,
                mensagemDoBoleto(item),
                telefone: telefone,
              ),
              icon: const Icon(Icons.message),
              label: const Text('1. Enviar resumo'),
            ),
            FilledButton.icon(
              onPressed: enviarCodigo,
              icon: const Icon(Icons.qr_code),
              label: Text(
                item.ehPix ? '2. Enviar só o Pix' : '2. Enviar só o código',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void abrirEnvioDeBoletosEmLote(
  BuildContext context, {
  required Pessoa pessoa,
  required List<BoletoDetalhado> boletos,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _EnvioBoletosEmLote(pessoa: pessoa, boletos: boletos),
  );
}

class _EnvioBoletosEmLote extends ConsumerStatefulWidget {
  const _EnvioBoletosEmLote({required this.pessoa, required this.boletos});

  final Pessoa pessoa;
  final List<BoletoDetalhado> boletos;

  @override
  ConsumerState<_EnvioBoletosEmLote> createState() =>
      _EnvioBoletosEmLoteState();
}

class _EnvioBoletosEmLoteState extends ConsumerState<_EnvioBoletosEmLote> {
  late final Set<int> _selecionados = {
    for (final b in widget.boletos)
      if (b.paraPagar != null) b.boleto.id,
  };

  @override
  void initState() {
    super.initState();
    if (_selecionados.isEmpty) {
      for (final b in widget.boletos) {
        _selecionados.add(b.boleto.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final escolhidos = [
      for (final b in widget.boletos)
        if (_selecionados.contains(b.boleto.id)) b,
    ];
    final mensagem = mensagemDeBoletosEmLote(
      nome: widget.pessoa.nome,
      itens: escolhidos,
    );
    final telefone = widget.pessoa.ehEu ? null : widget.pessoa.telefone;

    Future<void> enviar() async {
      final repositorio = ref.read(repositorioProvider);
      final navegador = Navigator.of(context);
      final abriu = await enviarNoWhatsApp(
        context,
        ref,
        mensagem,
        telefone: telefone,
      );
      if (!abriu || !context.mounted) return;
      if (!await perguntarSeEnviou(context)) return;
      final agora = DateTime.now();
      for (final item in escolhidos) {
        await repositorio.marcarBoletoEnviado(item.boleto.id, agora);
      }
      if (context.mounted) navegador.pop();
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              'Enviar contas para ${widget.pessoa.nome}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final item in widget.boletos)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _selecionados.contains(item.boleto.id),
                onChanged: (marcado) => setState(() {
                  if (marcado ?? false) {
                    _selecionados.add(item.boleto.id);
                  } else {
                    _selecionados.remove(item.boleto.id);
                  }
                }),
                title: Text(item.boleto.descricao),
                subtitle: Text(
                  [
                    'Vence ${formatarData(item.boleto.vencimento)}',
                    if (item.boleto.valorCentavos case final v?)
                      formatarCentavos(v),
                    if (item.paraPagar == null)
                      'Sem código/Pix'
                    else
                      item.ehPix ? 'Pix' : 'Boleto',
                  ].join(' · '),
                ),
              ),
            if (escolhidos.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(raioPequeno),
                ),
                child: SelectableText(mensagem),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final mensageiro = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: mensagem));
                  mensageiro.showSnackBar(
                    const SnackBar(content: Text('Mensagem copiada.')),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copiar mensagem'),
              ),
              FilledButton.icon(
                onPressed: enviar,
                icon: const Icon(Icons.send),
                label: Text(
                  'Enviar ${escolhidos.length} '
                  '${escolhidos.length == 1 ? 'conta' : 'contas'} no WhatsApp',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
