import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import '../../app/provedores.dart';
import '../../app/rotina.dart';
import '../../core/datas.dart';
import '../../dominio/avisos.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../servicos/arquivos.dart';
import '../../servicos/backup.dart';
import '../../servicos/nuvem.dart';

mixin AcoesDeAjustes<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool ocupado = false;

  Future<void> executar(Future<String?> Function() tarefa) async {
    final mensageiro = ScaffoldMessenger.of(context);
    setState(() => ocupado = true);
    String? mensagem;
    try {
      mensagem = await tarefa();
    } on BackupInvalido catch (erro) {
      mensagem = erro.motivo;
    } on SemPermissaoGoogle {
      mensagem = 'Sem permissão para usar o Google Drive.';
    } on Exception catch (erro) {
      debugPrint('Falha nos ajustes: $erro');
      mensagem = 'Não foi possível concluir. Tente de novo.';
    }
    if (mensagem != null) {
      mensageiro
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(mensagem)));
    }
    if (mounted) setState(() => ocupado = false);
  }

  Future<String?> fazerBackup() async {
    final agora = ref.read(agoraProvider)();
    final registro = ref.read(ultimoBackupProvider.notifier);
    final arquivos = ref.read(arquivosProvider);
    final conteudo = await gerarBackup(ref.read(bancoProvider), agora);
    final enviado = await arquivos.compartilhar(
      'avia-backup-${dataParaTexto(agora)}.json',
      conteudo,
    );
    if (!enviado) return 'Backup cancelado.';
    await registro.registrar(agora);
    return null;
  }

  Future<String?> restaurar() async {
    final banco = ref.read(bancoProvider);
    final arquivos = ref.read(arquivosProvider);
    final repositorio = ref.read(repositorioProvider);
    final agora = ref.read(agoraProvider)();
    final hoje = ref.read(hojeProvider);
    final texto = await arquivos.escolher();
    if (texto == null) return null;
    return substituirPor(texto, banco, arquivos, repositorio, agora, hoje);
  }

  Future<String?> restaurarDoDrive() async {
    final banco = ref.read(bancoProvider);
    final arquivos = ref.read(arquivosProvider);
    final repositorio = ref.read(repositorioProvider);
    final agora = ref.read(agoraProvider)();
    final hoje = ref.read(hojeProvider);
    final texto = await ref.read(nuvemProvider).baixarBackup();
    if (texto == null) return 'Não há backup no Drive.';
    return substituirPor(texto, banco, arquivos, repositorio, agora, hoje);
  }

  Future<String?> substituirPor(
    String texto,
    Banco banco,
    ArquivosDeBackup arquivos,
    Repositorio repositorio,
    DateTime agora,
    DateTime hoje,
  ) async {
    final conteudo = lerBackup(texto, versaoAtual: banco.schemaVersion);
    if (!mounted) return null;
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Restaurar backup?'),
        content: Text(
          'Backup de ${formatarData(conteudo.criadoEm)}, com '
          '${conteudo.boletos.length} boleto(s) e '
          '${conteudo.cobrancas.length} cobrança(s).\n\n'
          'Os dados atuais serão substituídos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Substituir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return null;
    await arquivos.guardarCopia(
      'antes-de-restaurar.json',
      await gerarBackup(banco, agora),
    );
    await restaurarBackup(banco, conteudo);
    await repositorio.gerarRecorrencias(hoje);
    return 'Backup restaurado.';
  }

  Future<String?> enviarAoDrive() async =>
      await enviarBackupAoDrive(ref, podePerguntar: true)
      ? 'Backup salvo no Drive, na pasta Avia.'
      : 'Não há dados para salvar.';

  Future<String?> ligarDriveAutomatico(bool ligar) async {
    final preferencia = ref.read(driveAutomaticoProvider.notifier);
    if (ligar) await enviarBackupAoDrive(ref, podePerguntar: true);
    await preferencia.definir(ligar);
    return null;
  }

  Future<String?> ligarNuvem(bool ligar) async {
    final preferencia = ref.read(nuvemAtivaProvider.notifier);
    if (!ligar) {
      await preferencia.definir(false);
      await ref.read(nuvemAoVivoProvider).desligar();
      return null;
    }
    await (await ref.read(sincronizadorProvider.future)).enfileirarTudo();
    await preferencia.definir(true);
    await ref.read(nuvemAoVivoProvider).ligar();
    final erro = await ref.read(envioParaNuvemProvider.notifier).enviar();
    return erro ?? 'Seus dados estão sendo salvos na nuvem.';
  }

  Future<String?> ligarBloqueio(bool ligar) async {
    final bloqueio = ref.read(bloqueioProvider);
    final preferencia = ref.read(bloqueioLigadoProvider.notifier);
    if (ligar && !await bloqueio.disponivel()) {
      return 'Configure uma senha ou digital no celular primeiro.';
    }
    if (!await bloqueio.autenticar()) return 'Não foi possível confirmar.';
    await preferencia.definir(ligar);
    return null;
  }

  Future<void> ligarAvisos(ConfigAvisos config, bool ligar) async {
    final mensageiro = ScaffoldMessenger.of(context);
    final avisos = ref.read(avisosProvider);
    await ref
        .read(configAvisosProvider.notifier)
        .salvar(config.copiar(ativos: ligar));
    if (ligar && !await avisos.pedirPermissao()) {
      mensageiro.showSnackBar(
        const SnackBar(
          content: Text('Permita as notificações do Avia! no Android.'),
        ),
      );
    }
  }

  Future<void> escolherHorario(ConfigAvisos config) async {
    final escolhido = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: config.hora, minute: config.minuto),
    );
    if (escolhido == null) return;
    await ref
        .read(configAvisosProvider.notifier)
        .salvar(config.copiar(hora: escolhido.hour, minuto: escolhido.minute));
  }
}

String megas(int bytes) =>
    '${(bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} MB';
