import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../comum/componentes.dart';

enum OrigemDoAnexo { camera, galeria, arquivo }

/// Um arquivo já escolhido, mas ainda não guardado.
typedef AnexoEscolhido = ({TipoDeAnexo tipo, String nome, Uint8List dados});

typedef EscolhedorDeArquivo = Future<(String, Uint8List)?> Function(
  OrigemDoAnexo origem,
);

final escolhedorDeArquivoProvider = Provider<EscolhedorDeArquivo>(
  (ref) => _escolherArquivo,
);

Future<(String, Uint8List)?> _escolherArquivo(OrigemDoAnexo origem) async {
  if (origem == OrigemDoAnexo.arquivo) {
    final arquivo = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    return arquivo == null ? null : (arquivo.name, await arquivo.readAsBytes());
  }
  final imagem = await ImagePicker().pickImage(
    source: origem == OrigemDoAnexo.camera
        ? ImageSource.camera
        : ImageSource.gallery,
    maxWidth: 1600,
    imageQuality: 80,
  );
  return imagem == null ? null : (imagem.name, await imagem.readAsBytes());
}

/// Pergunta de onde vem o arquivo e o que ele é. Nulo quando a pessoa desiste
/// ou quando não deu certo, e aí o motivo já foi avisado.
Future<AnexoEscolhido?> escolherAnexo(
  BuildContext context,
  WidgetRef ref,
) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final escolher = ref.read(escolhedorDeArquivoProvider);
  final escolha = await showModalBottomSheet<(TipoDeAnexo, OrigemDoAnexo)>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (folha) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            for (final tipo in TipoDeAnexo.values)
              for (final (origem, icone, nome) in const [
                (OrigemDoAnexo.camera, Icons.photo_camera, 'Tirar foto'),
                (OrigemDoAnexo.galeria, Icons.image, 'Imagem da galeria'),
                (OrigemDoAnexo.arquivo, Icons.attach_file, 'PDF ou arquivo'),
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
  if (escolha == null) return null;
  try {
    final arquivo = await escolher(escolha.$2);
    if (arquivo == null) return null;
    final (nome, dados) = arquivo;
    // Avisa agora, e não depois que a conta já foi salva.
    if (dados.isEmpty || dados.length > tamanhoMaximoDoAnexo) {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('O arquivo deve ter até 5 MB.')),
      );
      return null;
    }
    return (tipo: escolha.$1, nome: nome, dados: dados);
  } on Exception {
    mensageiro.showSnackBar(
      const SnackBar(content: Text('Não foi possível anexar')),
    );
    return null;
  }
}

const _rotuloPadrao = 'Anexar foto, PDF ou comprovante';

/// O mesmo botão na fatura do cartão.
const rotuloDoBoletoDaFatura = 'Anexar boleto da fatura';

/// Fotos e arquivos de uma conta ou cobrança que já existe.
class SecaoDeAnexos extends ConsumerWidget {
  const SecaoDeAnexos({
    super.key,
    this.boletoId,
    this.cobrancaId,
    this.rotulo = _rotuloPadrao,
  });

  final String rotulo;

  final int? boletoId;
  final int? cobrancaId;

  Future<void> _adicionar(BuildContext context, WidgetRef ref) async {
    final mensageiro = ScaffoldMessenger.of(context);
    final repositorio = ref.read(repositorioProvider);
    final anexo = await escolherAnexo(context, ref);
    if (anexo == null) return;
    try {
      await repositorio.anexar(
        boletoId: boletoId,
        cobrancaId: cobrancaId,
        tipo: anexo.tipo,
        nome: anexo.nome,
        dados: anexo.dados,
      );
    } on Exception {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Não foi possível anexar')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anexos =
        ref
            .watch(anexosProvider((boletoId: boletoId, cobrancaId: cobrancaId)))
            .value ??
        const <Anexo>[];
    return _Lista(
      itens: [
        for (final anexo in anexos)
          _ItemDeAnexo(
            key: ValueKey(anexo.id),
            anexo: (tipo: anexo.tipo, nome: anexo.nome, dados: anexo.dados),
            aoRemover: () async {
              final repositorio = ref.read(repositorioProvider);
              if (await confirmarExclusao(context, 'O anexo será apagado.')) {
                await repositorio.excluirAnexo(anexo.id);
              }
            },
          ),
      ],
      rotulo: rotulo,
      aoAdicionar: () => _adicionar(context, ref),
    );
  }
}

/// Anexos de uma conta que ainda está sendo criada: ficam na memória e só são
/// guardados quando ela é salva.
class AnexosDaContaNova extends ConsumerWidget {
  const AnexosDaContaNova({
    super.key,
    required this.anexos,
    required this.aoMudar,
    this.rotulo = _rotuloPadrao,
  });

  final String rotulo;

  final List<AnexoEscolhido> anexos;
  final ValueChanged<List<AnexoEscolhido>> aoMudar;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Lista(
    itens: [
      for (final (i, anexo) in anexos.indexed)
        _ItemDeAnexo(
          anexo: anexo,
          aoRemover: () => aoMudar([...anexos]..removeAt(i)),
        ),
    ],
    rotulo: rotulo,
    aoAdicionar: () async {
      final novo = await escolherAnexo(context, ref);
      if (novo != null && context.mounted) aoMudar([...anexos, novo]);
    },
  );
}

class _Lista extends StatelessWidget {
  const _Lista({
    required this.itens,
    required this.rotulo,
    required this.aoAdicionar,
  });

  final String rotulo;

  final List<Widget> itens;
  final VoidCallback aoAdicionar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ...itens,
      OutlinedButton.icon(
        onPressed: aoAdicionar,
        icon: const Icon(Icons.add_a_photo),
        label: Text(rotulo),
      ),
    ],
  );
}

class _ItemDeAnexo extends StatelessWidget {
  const _ItemDeAnexo({super.key, required this.anexo, required this.aoRemover});

  final AnexoEscolhido anexo;
  final VoidCallback aoRemover;

  Future<void> _enviar() async {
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
  Widget build(BuildContext context) {
    final ehPdf = _tipoMime(anexo.nome) == 'application/pdf';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox.square(
        dimension: 52,
        child: ehPdf
            ? const Icon(Icons.picture_as_pdf)
            : ClipRRect(
                borderRadius: BorderRadius.circular(raioPequeno),
                child: Image.memory(
                  anexo.dados,
                  fit: BoxFit.cover,
                  // A foto inteira na memória só para uma miniatura pesaria.
                  cacheWidth: 156,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                ),
              ),
      ),
      title: Text(anexo.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        anexo.tipo == TipoDeAnexo.comprovante ? 'Comprovante' : 'Conta',
      ),
      onTap: ehPdf
          ? _enviar
          : () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                clipBehavior: Clip.antiAlias,
                child: InteractiveViewer(child: Image.memory(anexo.dados)),
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Enviar arquivo',
            onPressed: _enviar,
            icon: const Icon(Icons.share),
          ),
          IconButton(
            tooltip: 'Remover anexo',
            onPressed: aoRemover,
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
    );
  }
}
