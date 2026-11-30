import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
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
