import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../comum/componentes.dart';

enum _Origem { camera, galeria, arquivo }

class SecaoDeAnexos extends ConsumerWidget {
  const SecaoDeAnexos({super.key, this.boletoId, this.cobrancaId});

  final int? boletoId;
  final int? cobrancaId;

  static Future<(String, Uint8List)?> _escolher(_Origem origem) async {
    if (origem == _Origem.arquivo) {
      final arquivo = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      return arquivo == null
          ? null
          : (arquivo.name, await arquivo.readAsBytes());
    }
    final imagem = await ImagePicker().pickImage(
      source: origem == _Origem.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    return imagem == null ? null : (imagem.name, await imagem.readAsBytes());
  }

  Future<void> _adicionar(BuildContext context, WidgetRef ref) async {
    final mensageiro = ScaffoldMessenger.of(context);
    final repositorio = ref.read(repositorioProvider);
    final escolha = await showModalBottomSheet<(TipoDeAnexo, _Origem)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (folha) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final tipo in TipoDeAnexo.values)
                for (final (origem, icone, nome) in const [
                  (_Origem.camera, Icons.photo_camera, 'Tirar foto'),
                  (_Origem.galeria, Icons.image, 'Imagem da galeria'),
                  (_Origem.arquivo, Icons.attach_file, 'PDF ou arquivo'),
                ])
                  ListTile(
                    leading: Icon(icone),
                    title: Text(
                      '$nome · ${tipo == TipoDeAnexo.documento ? 'conta' : 'comprovante'}',
                    ),
                    onTap: () => Navigator.pop(folha, (tipo, origem)),
                  ),
            ],
          ),
        ),
      ),
    );
    if (escolha == null) return;
    try {
      final arquivo = await _escolher(escolha.$2);
      if (arquivo == null) return;
      await repositorio.anexar(
        boletoId: boletoId,
        cobrancaId: cobrancaId,
        tipo: escolha.$1,
        nome: arquivo.$1,
        dados: arquivo.$2,
      );
    } on AlteracaoNaoPermitida catch (erro) {
      mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
    } on Exception {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Não foi possível anexar')),
      );
    }
  }

  Future<void> _enviar(Anexo anexo) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(anexo.dados, mimeType: _tipoMime(anexo.nome))],
        fileNameOverrides: [anexo.nome],
      ),
    );
  }

  static String _tipoMime(String nome) {
    final minusculo = nome.toLowerCase();
    if (minusculo.endsWith('.pdf')) return 'application/pdf';
    return minusculo.endsWith('.png') ? 'image/png' : 'image/jpeg';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anexos =
        ref
            .watch(anexosProvider((boletoId: boletoId, cobrancaId: cobrancaId)))
            .value ??
        const <Anexo>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final anexo in anexos)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _tipoMime(anexo.nome) == 'application/pdf'
                  ? Icons.picture_as_pdf
                  : Icons.image,
            ),
            title: Text(
              anexo.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              anexo.tipo == TipoDeAnexo.comprovante ? 'Comprovante' : 'Conta',
            ),
            onTap: _tipoMime(anexo.nome) == 'application/pdf'
                ? () => _enviar(anexo)
                : () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      child: InteractiveViewer(
                        child: Image.memory(anexo.dados),
                      ),
                    ),
                  ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Enviar arquivo',
                  onPressed: () => _enviar(anexo),
                  icon: const Icon(Icons.share),
                ),
                IconButton(
                  tooltip: 'Remover anexo',
                  onPressed: () async {
                    final repositorio = ref.read(repositorioProvider);
                    if (await confirmarExclusao(
                      context,
                      'O anexo será apagado.',
                    )) {
                      await repositorio.excluirAnexo(anexo.id);
                    }
                  },
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => _adicionar(context, ref),
          icon: const Icon(Icons.attach_file),
          label: const Text('Anexar foto, PDF ou comprovante'),
        ),
      ],
    );
  }
}
