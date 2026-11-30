import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dominio/mensagens.dart';

Future<bool> enviarNoWhatsApp(
  BuildContext context,
  WidgetRef ref,
  String mensagem, {
  String? telefone,
}) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final abrir = ref.read(abrirLinkProvider);
  var abriu = false;
  try {
    abriu = await abrir(linkDoWhatsApp(mensagem, telefone: telefone));
  } on Exception {
    abriu = false;
  }
  if (!abriu) {
    mensageiro.showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o WhatsApp')),
    );
  }
  return abriu;
}

Future<bool> perguntarSeEnviou(BuildContext context) async {
  final resposta = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogo) => AlertDialog(
      title: const Text('Enviou?'),
      content: const Text('Confirme depois de tocar em enviar no WhatsApp.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: const Text('Ainda não'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: const Text('Enviei'),
        ),
      ],
    ),
  );
  return resposta ?? false;
}
