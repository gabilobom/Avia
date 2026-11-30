import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/resumo_da_tela.dart';
import '../servicos/backup.dart';
import '../servicos/bloqueio.dart';
import '../servicos/compartilhados.dart';
import '../servicos/nuvem.dart';
import '../servicos/widget_da_tela.dart';
import '../dados/repositorio.dart';
import 'provedores.dart';
import 'rotina.dart';

class LimparAnexos extends AsyncNotifier<bool> {
  static const _chave = 'limpar_anexos';

  @override
  Future<bool> build() async =>
      (await SharedPreferences.getInstance()).getBool(_chave) ?? true;

  Future<void> salvar(bool ligar) async {
    state = AsyncData(ligar);
    await (await SharedPreferences.getInstance()).setBool(_chave, ligar);
  }
}

final limparAnexosProvider = AsyncNotifierProvider<LimparAnexos, bool>(
  LimparAnexos.new,
);

final tamanhoDosAnexosProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioProvider).observarTamanhoDosAnexos(),
);

final bloqueioProvider = Provider<Bloqueio>((ref) => BloqueioDoAparelho());

final nuvemProvider = Provider<Nuvem>((ref) => NuvemGoogle());

final compartilhadosProvider = Provider<Compartilhados>(
  (ref) => CompartilhadosDoAndroid(),
);

class Preferencia extends AsyncNotifier<bool> {
  Preferencia(this.nome);

  final String nome;

  @override
  Future<bool> build() async {
    final preferencias = await SharedPreferences.getInstance();
    return preferencias.getBool(nome) ?? false;
  }

  Future<void> definir(bool valor) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setBool(nome, valor);
    state = AsyncData(valor);
  }
}

final widgetDaTelaProvider = Provider<WidgetDaTela>((ref) => WidgetDoAndroid());

final resumoDaTelaProvider = Provider<({String titulo, String detalhe})?>((
  ref,
) {
  final boletos = ref.watch(boletosProvider).value;
  final cobrancas = ref.watch(cobrancasProvider).value;
  final bloqueio = ref.watch(bloqueioLigadoProvider).value;
  if (boletos == null || cobrancas == null || bloqueio == null) return null;
  return resumoDaTela(
    boletos: boletos,
    cobrancas: cobrancas,
    hoje: ref.watch(hojeProvider),
    ocultarValores: bloqueio,
  );
});

final bloqueioLigadoProvider = AsyncNotifierProvider<Preferencia, bool>(
  () => Preferencia('bloqueio'),
);

final driveAutomaticoProvider = AsyncNotifierProvider<Preferencia, bool>(
  () => Preferencia('drive_automatico'),
);

Future<bool> enviarBackupAoDrive(
  WidgetRef ref, {
  required bool podePerguntar,
}) async {
  final banco = ref.read(bancoProvider);
  final nuvem = ref.read(nuvemProvider);
  final registro = ref.read(ultimoBackupProvider.notifier);
  final agora = ref.read(agoraProvider)();
  final temDados =
      (await banco.select(banco.boletos).get()).isNotEmpty ||
      (await banco.select(banco.compras).get()).isNotEmpty ||
      (await banco.select(banco.entradas).get()).isNotEmpty;
  if (!temDados) return false;
  await nuvem.enviarBackup(
    await gerarBackup(banco, agora),
    podePerguntar: podePerguntar,
  );
  await registro.registrar(agora);
  return true;
}

Future<void> migrarCartaoAntigo(Repositorio repositorio) async {
  final preferencias = await SharedPreferences.getInstance();
  final fechamento = preferencias.getInt('cartao_fechamento');
  final vencimento = preferencias.getInt('cartao_vencimento');
  if (fechamento == null || vencimento == null) return;
  await repositorio.migrarCartao(fechamento, vencimento);
  await preferencias.remove('cartao_fechamento');
  await preferencias.remove('cartao_vencimento');
}
