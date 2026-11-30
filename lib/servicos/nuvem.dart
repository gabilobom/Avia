import '../dominio/importacao.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/gmail/v1.dart' as gmail;
import 'package:googleapis_auth/googleapis_auth.dart';

import 'backup.dart';
import 'google.dart';

class SemPermissaoGoogle implements Exception {
  const SemPermissaoGoogle();
}

class PdfDoEmail {
  const PdfDoEmail({required this.nome, required this.dados});

  final String nome;
  final Uint8List dados;
}

class EmailDeConta {
  const EmailDeConta({
    required this.remetente,
    required this.assunto,
    required this.texto,
    this.pdfs = const [],
  });

  final String remetente;
  final String assunto;
  final String texto;
  final List<PdfDoEmail> pdfs;
}

abstract interface class Nuvem {
  Future<void> enviarBackup(String conteudo, {required bool podePerguntar});

  Future<String?> baixarBackup();

  Future<List<EmailDeConta>> buscarContasNoGmail();
}

const pastaDoBackup = 'Avia';
const prefixoDoBackup = 'Avia_controle_financeiro_';
const backupsGuardados = 10;

String nomeDoBackup(DateTime agora) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '$prefixoDoBackup${agora.year}-${dois(agora.month)}-${dois(agora.day)}'
      '_${dois(agora.hour)}-${dois(agora.minute)}-${dois(agora.second)}.json';
}

const _tamanhoMaximoDoBackup = 80 * 1024 * 1024;
const _tamanhoMaximoDoPdf = 5 * 1024 * 1024;
const _maximoDeEmails = 25;
const consultaDoGmail =
    'newer_than:60d '
    '{boleto fatura vencimento cobrança "linha digitável" '
    '"pix copia e cola" "código de barras"}';

class NuvemGoogle implements Nuvem {
  Future<T> _comAcesso<T>(
    String escopo,
    bool podePerguntar,
    Future<T> Function(AuthClient cliente) tarefa,
  ) async {
    await googlePronto;
    final autorizador = GoogleSignIn.instance.authorizationClient;
    var acesso = await autorizador.authorizationForScopes([escopo]);
    if (acesso == null) {
      if (!podePerguntar) throw const SemPermissaoGoogle();
      try {
        acesso = await autorizador.authorizeScopes([escopo]);
      } on GoogleSignInException {
        throw const SemPermissaoGoogle();
      }
    }
    final cliente = acesso.authClient(scopes: [escopo]);
    try {
      return await tarefa(cliente);
    } finally {
      cliente.close();
    }
  }

  Future<String> _pastaDoBackup(drive.DriveApi api) async {
    final lista = await api.files.list(
      q:
          "name = '$pastaDoBackup' and trashed = false and "
          "mimeType = 'application/vnd.google-apps.folder'",
      $fields: 'files(id)',
    );
    final existente = lista.files?.firstOrNull?.id;
    if (existente != null) return existente;
    final pasta = await api.files.create(
      drive.File(
        name: pastaDoBackup,
        mimeType: 'application/vnd.google-apps.folder',
      ),
    );
    return pasta.id!;
  }

  Future<List<drive.File>> _backups(drive.DriveApi api) async =>
      (await api.files.list(
        q: "name contains '$prefixoDoBackup' and trashed = false",
        orderBy: 'createdTime desc',
        pageSize: 100,
        $fields: 'files(id,name)',
      )).files ??
      const [];

  @override
  Future<void> enviarBackup(String conteudo, {required bool podePerguntar}) =>
      _comAcesso(drive.DriveApi.driveFileScope, podePerguntar, (cliente) async {
        final api = drive.DriveApi(cliente);
        final bytes = utf8.encode(conteudo);
        await api.files.create(
          drive.File(
            name: nomeDoBackup(DateTime.now()),
            parents: [await _pastaDoBackup(api)],
            mimeType: 'application/json',
          ),
          uploadMedia: drive.Media(
            Stream.value(bytes),
            bytes.length,
            contentType: 'application/json',
          ),
        );
        for (final antigo in (await _backups(api)).skip(backupsGuardados)) {
          await api.files.delete(antigo.id!);
        }
      });

  @override
  Future<String?> baixarBackup() =>
      _comAcesso(drive.DriveApi.driveFileScope, true, (cliente) async {
        final api = drive.DriveApi(cliente);
        final id = (await _backups(api)).firstOrNull?.id;
        if (id == null) return null;
        final midia = await api.files.get(
          id,
          downloadOptions: drive.DownloadOptions.fullMedia,
        ) as drive.Media;
        final bytes = BytesBuilder(copy: false);
        await for (final parte in midia.stream) {
          bytes.add(parte);
          if (bytes.length > _tamanhoMaximoDoBackup) {
            throw const BackupInvalido('Backup grande demais.');
          }
        }
        return utf8.decode(bytes.takeBytes());
      });

  @override
  Future<List<EmailDeConta>> buscarContasNoGmail() => _comAcesso(
    gmail.GmailApi.gmailReadonlyScope,
    true,
    (cliente) async {
      final api = gmail.GmailApi(cliente);
      final lista = await api.users.messages.list(
        'me',
        q: consultaDoGmail,
        maxResults: _maximoDeEmails,
      );
      final achados = <EmailDeConta>[];
      for (final referencia in lista.messages ?? <gmail.Message>[]) {
        final mensagem = await api.users.messages.get('me', referencia.id!);
        String cabecalho(String nome) =>
            mensagem.payload?.headers
                ?.where((h) => h.name?.toLowerCase() == nome)
                .firstOrNull
                ?.value ??
            '';
        final textos = <String>[];
        final pdfs = <PdfDoEmail>[];
        final fila = <gmail.MessagePart>[?mensagem.payload];
        while (fila.isNotEmpty) {
          final parte = fila.removeLast();
          fila.addAll(parte.parts ?? const []);
          final tipo = parte.mimeType?.toLowerCase() ?? '';
          if (parte.body?.data != null &&
              (tipo == 'text/plain' || tipo == 'text/html')) {
            final conteudo = utf8.decode(
              parte.body!.dataAsBytes,
              allowMalformed: true,
            );
            textos.add(tipo == 'text/html' ? textoDoHtml(conteudo) : conteudo);
            continue;
          }
          final nome = parte.filename ?? '';
          final anexo = parte.body?.attachmentId;
          if (!nome.toLowerCase().endsWith('.pdf') ||
              anexo == null ||
              (parte.body?.size ?? 0) > _tamanhoMaximoDoPdf) {
            continue;
          }
          final corpo = await api.users.messages.attachments.get(
            'me',
            referencia.id!,
            anexo,
          );
          if (corpo.data == null) continue;
          pdfs.add(
            PdfDoEmail(
              nome: nome,
              dados: Uint8List.fromList(corpo.dataAsBytes),
            ),
          );
        }
        achados.add(
          EmailDeConta(
            remetente: cabecalho('from'),
            assunto: cabecalho('subject'),
            texto: textos.join('\n'),
            pdfs: pdfs,
          ),
        );
      }
      return achados;
    },
  );
}
