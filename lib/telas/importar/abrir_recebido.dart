import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dominio/busca_de_codigo.dart';
import '../../dominio/importacao.dart';
import '../../servicos/aparelho.dart';
import '../../servicos/compartilhados.dart';
import '../boletos/formulario_boleto.dart';
import '../comum/componentes.dart';

Future<void> abrirRecebido(
  BuildContext context,
  WidgetRef ref,
  ItemRecebido item,
) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final hoje = ref.read(hojeProvider);
  var texto = item.texto ?? '';
  String? aviso;
  if (item.pdf case final dados?) {
    try {
      texto = await ref.read(aparelhoProvider).textoDoPdf(dados);
    } on PdfProtegido {
      aviso = 'PDF com senha: preencha o boleto manualmente.';
    } on Exception {
      aviso = 'Não consegui ler o PDF.';
    }
  }
  final codigos = encontrarCodigos(texto, hoje);
  if (codigos.isEmpty) {
    aviso ??= 'Não achei um código de boleto.';
    if (item.pdf == null) {
      mensageiro.showSnackBar(SnackBar(content: Text(aviso)));
      return;
    }
  } else if (codigos.length > 1) {
    aviso = 'Há ${codigos.length} códigos. Usei o primeiro: confira.';
  }
  if (!context.mounted) return;
  abrirTela(
    context,
    FormularioBoleto(
      inicial: BoletoInicial(
        codigo: codigos.firstOrNull?.linhaDigitavel ?? '',
        descricao: item.pdf == null ? null : descricaoDoArquivo(item.nome),
        anexoNome: item.nome,
        anexo: item.pdf,
      ),
    ),
  );
  if (aviso != null) {
    mensageiro.showSnackBar(SnackBar(content: Text(aviso)));
  }
}
