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

class PdfDeEmail {
  const PdfDeEmail({
    required this.remetente,
    required this.assunto,
    required this.nome,
    required this.dados,
  });

  final String remetente;
  final String assunto;
  final String nome;
  final Uint8List dados;
}

abstract interface class Nuvem {
  Future<void> enviarBackup(String conteudo, {required bool podePerguntar});

  Future<String?> baixarBackup();

  Future<List<PdfDeEmail>> buscarPdfsNoGmail();
}

const _arquivo = 'avia-backup.json';
const _tamanhoMaximoDoBackup = 80 * 1024 * 1024;
const _tamanhoMaximoDoPdf = 5 * 1024 * 1024;
const _maximoDeEmails = 20;
const consultaDoGmail =
    'has:attachment filename:pdf newer_than:60d '
    '{boleto fatura vencimento cobrança}';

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

  Future<String?> _idDoBackup(drive.DriveApi api) async {
    final lista = await api.files.list(
      spaces: 'appDataFolder',
      q: "name = '$_arquivo' and trashed = false",
      orderBy: 'modifiedTime desc',
      $fields: 'files(id)',
    );
    return lista.files?.firstOrNull?.id;
  }

  @override
  Future<void> enviarBackup(String conteudo, {required bool podePerguntar}) =>
      _comAcesso(drive.DriveApi.driveAppdataScope, podePerguntar, (
        cliente,
      ) async {
        final api = drive.DriveApi(cliente);
        final bytes = utf8.encode(conteudo);
        final midia = drive.Media(
          Stream.value(bytes),
          bytes.length,
          contentType: 'application/json',
        );
        final id = await _idDoBackup(api);
        if (id == null) {
          await api.files.create(
            drive.File(name: _arquivo, parents: ['appDataFolder']),
            uploadMedia: midia,
          );
        } else {
          await api.files.update(drive.File(), id, uploadMedia: midia);
        }
      });

  @override
  Future<String?> baixarBackup() =>
      _comAcesso(drive.DriveApi.driveAppdataScope, true, (cliente) async {
        final api = drive.DriveApi(cliente);
        final id = await _idDoBackup(api);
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
  Future<List<PdfDeEmail>> buscarPdfsNoGmail() =>
      _comAcesso(gmail.GmailApi.gmailReadonlyScope, true, (cliente) async {
        final api = gmail.GmailApi(cliente);
        final lista = await api.users.messages.list(
          'me',
          q: consultaDoGmail,
          maxResults: _maximoDeEmails,
        );
        final achados = <PdfDeEmail>[];
        for (final referencia in lista.messages ?? <gmail.Message>[]) {
          final mensagem = await api.users.messages.get('me', referencia.id!);
          String cabecalho(String nome) =>
              mensagem.payload?.headers
                  ?.where((h) => h.name?.toLowerCase() == nome)
                  .firstOrNull
                  ?.value ??
              '';
          final fila = <gmail.MessagePart>[?mensagem.payload];
          while (fila.isNotEmpty) {
            final parte = fila.removeLast();
            fila.addAll(parte.parts ?? const []);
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
            achados.add(
              PdfDeEmail(
                remetente: cabecalho('from'),
                assunto: cabecalho('subject'),
                nome: nome,
                dados: Uint8List.fromList(corpo.dataAsBytes),
              ),
            );
          }
        }
        return achados;
      });
}
