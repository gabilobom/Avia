import 'package:flutter/foundation.dart' show kIsWeb;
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
import '../../servicos/convites.dart';
import '../../servicos/nuvem.dart';
import 'tela_convidados.dart';
import '../../servicos/sincronizacao.dart';
import '../comum/componentes.dart';
import 'tela_cartoes.dart';
import 'tela_categorias.dart';

class TelaAjustes extends ConsumerStatefulWidget {
  const TelaAjustes({super.key});

  @override
  ConsumerState<TelaAjustes> createState() => _TelaAjustesState();
}

class _TelaAjustesState extends ConsumerState<TelaAjustes> {
  bool _ocupado = false;

  Future<void> _executar(Future<String?> Function() tarefa) async {
    final mensageiro = ScaffoldMessenger.of(context);
    setState(() => _ocupado = true);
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
    if (mounted) setState(() => _ocupado = false);
  }

  Future<String?> _fazerBackup() async {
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

  Future<String?> _restaurar() async {
    final banco = ref.read(bancoProvider);
    final arquivos = ref.read(arquivosProvider);
    final repositorio = ref.read(repositorioProvider);
    final agora = ref.read(agoraProvider)();
    final hoje = ref.read(hojeProvider);
    final texto = await arquivos.escolher();
    if (texto == null) return null;
    return _substituirPor(texto, banco, arquivos, repositorio, agora, hoje);
  }

  Future<String?> _restaurarDoDrive() async {
    final banco = ref.read(bancoProvider);
    final arquivos = ref.read(arquivosProvider);
    final repositorio = ref.read(repositorioProvider);
    final agora = ref.read(agoraProvider)();
    final hoje = ref.read(hojeProvider);
    final texto = await ref.read(nuvemProvider).baixarBackup();
    if (texto == null) return 'Não há backup no Drive.';
    return _substituirPor(texto, banco, arquivos, repositorio, agora, hoje);
  }

  Future<String?> _substituirPor(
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

  Future<String?> _enviarAoDrive() async =>
      await enviarBackupAoDrive(ref, podePerguntar: true)
      ? 'Backup salvo no Drive, na pasta Avia.'
      : 'Não há dados para salvar.';

  Future<String?> _ligarDriveAutomatico(bool ligar) async {
    final preferencia = ref.read(driveAutomaticoProvider.notifier);
    if (ligar) await enviarBackupAoDrive(ref, podePerguntar: true);
    await preferencia.definir(ligar);
    return null;
  }

  Future<String?> _ligarNuvem(bool ligar) async {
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

  Future<String?> _ligarBloqueio(bool ligar) async {
    final bloqueio = ref.read(bloqueioProvider);
    final preferencia = ref.read(bloqueioLigadoProvider.notifier);
    if (ligar && !await bloqueio.disponivel()) {
      return 'Configure uma senha ou digital no celular primeiro.';
    }
    if (!await bloqueio.autenticar()) return 'Não foi possível confirmar.';
    await preferencia.definir(ligar);
    return null;
  }

  Future<void> _ligarAvisos(ConfigAvisos config, bool ligar) async {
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

  Future<void> _escolherHorario(ConfigAvisos config) async {
    final escolhido = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: config.hora, minute: config.minuto),
    );
    if (escolhido == null) return;
    await ref
        .read(configAvisosProvider.notifier)
        .salvar(config.copiar(hora: escolhido.hour, minuto: escolhido.minute));
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configAvisosProvider).value;
    final ultimo = ref.watch(ultimoBackupProvider).value;
    final textos = Theme.of(context).textTheme;
    String doisDigitos(int n) => n.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.label),
              title: const Text('Categorias e orçamento'),
              onTap: () => abrirTela(context, const TelaCategorias()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.credit_card),
              title: const Text('Cartões de crédito'),
              subtitle: Text(switch (ref.watch(cartoesProvider).value?.length ??
                  0) {
                0 => 'Cadastre para a fatura aparecer em Contas',
                1 => '1 cartão',
                final n => '$n cartões',
              }),
              onTap: () => abrirTela(context, const TelaCartoes()),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.photo_library),
              title: const Text('Apagar comprovantes antigos'),
              subtitle: Text(
                '$diasParaGuardarAnexos dias depois de pago ou do grupo '
                'encerrado. Anexos ocupam '
                '${_megas(ref.watch(tamanhoDosAnexosProvider).value ?? 0)}.',
              ),
              value: ref.watch(limparAnexosProvider).value ?? true,
              onChanged: (ligar) async {
                final repositorio = ref.read(repositorioProvider);
                await ref.read(limparAnexosProvider.notifier).salvar(ligar);
                if (ligar) {
                  await repositorio.limparAnexosAntigos(ref.read(hojeProvider));
                }
              },
            ),
            const SizedBox(height: 8),
            Text('Avisos', style: textos.titleLarge),
            if (kIsWeb)
              const Text(
                'Os avisos de vencimento funcionam no app Android. Na versão '
                'web, confira o Início.',
              ),
            if (config != null && !kIsWeb) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Receber lembretes'),
                value: config.ativos,
                onChanged: (ligar) => _ligarAvisos(config, ligar),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: config.ativos,
                leading: const Icon(Icons.schedule),
                title: const Text('Horário do aviso'),
                subtitle: Text(
                  'Por volta de ${doisDigitos(config.hora)}:'
                  '${doisDigitos(config.minuto)}',
                ),
                onTap: () => _escolherHorario(config),
              ),
              DropdownButtonFormField<int>(
                key: ValueKey(config.diasAntes),
                initialValue: config.diasAntes,
                decoration: const InputDecoration(
                  labelText: 'Avisar antes de vencer',
                  helperText: 'Repete todo dia até marcar como pago',
                ),
                items: [
                  for (final dias in ConfigAvisos.opcoesDeDiasAntes)
                    DropdownMenuItem(
                      value: dias,
                      child: Text(switch (dias) {
                        0 => 'Só no dia',
                        1 => '1 dia antes',
                        _ => '$dias dias antes',
                      }),
                    ),
                ],
                onChanged: config.ativos
                    ? (dias) => ref
                          .read(configAvisosProvider.notifier)
                          .salvar(config.copiar(diasAntes: dias))
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _ocupado
                  ? null
                  : () => _executar(() async {
                      final avisos = ref.read(avisosProvider);
                      if (!await avisos.pedirPermissao()) {
                        return 'Permita as notificações do Avia! no Android.';
                      }
                      await avisos.testar();
                      return null;
                    }),
              icon: const Icon(Icons.notifications_active),
              label: const Text('Testar notificação'),
            ),
            const SizedBox(height: 8),
            Text(
              'Os avisos cobrem os próximos $diasAgendados dias e são '
              'renovados quando o app é aberto. Se atrasarem, tire o Avia! '
              'da economia de bateria.',
              style: textos.bodySmall,
            ),
            const SizedBox(height: 24),
            Text('Backup', style: textos.titleLarge),
            const SizedBox(height: 4),
            Text(
              ultimo == null
                  ? 'Nenhum backup feito neste celular.'
                  : 'Último backup: ${formatarData(ultimo)}',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _ocupado ? null : () => _executar(_fazerBackup),
              icon: const Icon(Icons.upload_file),
              label: const Text('Fazer backup'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _ocupado ? null : () => _executar(_restaurar),
              icon: const Icon(Icons.restore),
              label: const Text('Restaurar backup'),
            ),
            const SizedBox(height: 8),
            Text(
              'O arquivo tem seus dados sem senha: não compartilhe com outras '
              'pessoas.',
              style: textos.bodySmall,
            ),
            const SizedBox(height: 24),
            Text('Google Drive', style: textos.titleLarge),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Backup automático'),
              subtitle: const Text(
                'Uma vez por dia, ao abrir o app, numa área privada do Avia!',
              ),
              value: ref.watch(driveAutomaticoProvider).value ?? false,
              onChanged: _ocupado
                  ? null
                  : (ligar) => _executar(() => _ligarDriveAutomatico(ligar)),
            ),
            OutlinedButton.icon(
              onPressed: _ocupado ? null : () => _executar(_enviarAoDrive),
              icon: const Icon(Icons.cloud_upload),
              label: const Text('Salvar no Drive agora'),
            ),
            const SizedBox(height: 16),
            if (ref.watch(acessoProvider).value == Acesso.dono)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.how_to_reg),
                title: const Text('Quem pode entrar'),
                subtitle: const Text('Convide ou remova pessoas por e-mail'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => abrirTela(context, const TelaConvidados()),
              ),
            Text('Nuvem (Firestore)', style: textos.titleLarge),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Salvar meus dados na nuvem'),
              subtitle: const Text(
                'Mesmos dados no celular, no PC e no iPhone. Só a sua conta '
                'acessa. Comprovantes ficam no aparelho e no Drive.',
              ),
              value: ref.watch(nuvemAtivaProvider).value ?? false,
              onChanged: _ocupado
                  ? null
                  : (ligar) => _executar(() => _ligarNuvem(ligar)),
            ),
            if (ref.watch(nuvemAtivaProvider).value ?? false)
              Builder(
                builder: (context) {
                  final uso = ref.watch(envioParaNuvemProvider);
                  final bytes = ref.watch(tamanhoNaNuvemProvider).value ?? 0;
                  final espaco = bytes / espacoGratuito;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(
                        'Espaço: ${_megas(bytes)} de 1 GB grátis '
                        '(${(espaco * 100).toStringAsFixed(espaco < 0.01 ? 2 : 0)}%)',
                      ),
                      LinearProgressIndicator(value: espaco.clamp(0, 1)),
                      Text(
                        'Gravações hoje: ${uso.gravacoesHoje} de '
                        '$limiteDiarioDeGravacoes '
                        '(o grátis vai até $gravacoesGratuitasPorDia)',
                      ),
                      LinearProgressIndicator(
                        value: uso.gravacoesHoje / limiteDiarioDeGravacoes,
                      ),
                      if (uso.limiteDoDia)
                        const Text(
                          'Limite do dia atingido. O envio volta amanhã, '
                          'sem perder nada.',
                        ),
                      if (espaco >= 0.5)
                        const Text(
                          'A nuvem passou da metade do espaço grátis. Apague '
                          'dados antigos ou fale comigo.',
                        ),
                      if (uso.pendentes > 0)
                        Text(
                          '${uso.pendentes} alteração(ões) esperando envio.',
                        ),
                      if (uso.erro case final erro?)
                        Text(
                          erro,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                    ],
                  );
                },
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _ocupado ? null : () => _executar(_restaurarDoDrive),
              icon: const Icon(Icons.cloud_download),
              label: const Text('Restaurar do Drive'),
            ),
            const SizedBox(height: 24),
            Text('Segurança', style: textos.titleLarge),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Bloquear com digital ou senha'),
              subtitle: const Text('Também esconde o app nos recentes'),
              value: ref.watch(bloqueioLigadoProvider).value ?? false,
              onChanged: _ocupado
                  ? null
                  : (ligar) => _executar(() => _ligarBloqueio(ligar)),
            ),
          ],
        ),
      ),
    );
  }
}

class LembreteDeBackup extends ConsumerWidget {
  const LembreteDeBackup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registro = ref.watch(ultimoBackupProvider);
    if (!registro.hasValue) return const SizedBox.shrink();
    final ultimo = registro.value;
    final hoje = ref.watch(hojeProvider);
    if (ultimo != null &&
        hoje.difference(ultimo).inDays < diasParaLembrarDoBackup) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.upload_file),
        title: Text(
          ultimo == null ? 'Faça seu primeiro backup' : 'Backup antigo',
        ),
        subtitle: const Text('Sem ele, perder o celular apaga os dados.'),
        onTap: () => abrirTela(context, const TelaAjustes()),
      ),
    );
  }
}

String _megas(int bytes) =>
    '${(bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} MB';
