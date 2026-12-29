import '../servicos/web.dart';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/resumo_da_tela.dart';
import '../servicos/backup.dart';
import '../servicos/bloqueio.dart';
import '../servicos/compartilhados.dart';
import '../servicos/nuvem.dart';
import '../servicos/widget_da_tela.dart';
import '../dados/ids.dart';
import '../dados/repositorio.dart';
import '../servicos/sincronizacao.dart';
import 'envios.dart';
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

final bloqueioProvider = Provider<Bloqueio>(
  (ref) => kIsWeb ? BloqueioDaWeb() : BloqueioDoAparelho(),
);

final nuvemProvider = Provider<Nuvem>((ref) => NuvemGoogle());

final compartilhadosProvider = Provider<Compartilhados>(
  (ref) => kIsWeb ? CompartilhadosDaWeb() : CompartilhadosDoAndroid(),
);

class Preferencia extends AsyncNotifier<bool> {
  Preferencia(this.nome, {this.padrao = false});

  final String nome;
  final bool padrao;

  @override
  Future<bool> build() async {
    final preferencias = await SharedPreferences.getInstance();
    return preferencias.getBool(nome) ?? padrao;
  }

  Future<void> definir(bool valor) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setBool(nome, valor);
    state = AsyncData(valor);
  }
}

/// Se o Início mostra o calendário no lugar da lista de contas.
final calendarioNoInicioProvider = AsyncNotifierProvider<Preferencia, bool>(
  () => Preferencia('inicio_calendario'),
);

/// Se o menu do lado está recolhido.
final menuEscondidoProvider = AsyncNotifierProvider<Preferencia, bool>(
  () => Preferencia('menu_escondido'),
);

final widgetDaTelaProvider = Provider<WidgetDaTela>(
  (ref) => kIsWeb ? WidgetDaWeb() : WidgetDoAndroid(),
);

final resumoDaTelaProvider = Provider<ResumoDaTela?>((ref) {
  final boletos = ref.watch(boletosProvider).value;
  final cobrancas = ref.watch(cobrancasProvider).value;
  final bloqueio = ref.watch(bloqueioLigadoProvider).value;
  final compartilhadas = ref.watch(parcelasRecebidasProvider).value ?? const [];
  if (boletos == null || cobrancas == null || bloqueio == null) return null;
  return resumoDaTela(
    boletos: boletos,
    cobrancas: cobrancas,
    hoje: ref.watch(hojeProvider),
    ocultarValores: bloqueio,
    compartilhadas: compartilhadas,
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

final nuvemAtivaProvider = AsyncNotifierProvider<Preferencia, bool>(
  () => Preferencia('nuvem_ativa', padrao: true),
);

Future<String> idDoAparelho() async {
  final preferencias = await SharedPreferences.getInstance();
  final salvo = preferencias.getString('aparelho_id');
  if (salvo != null) return salvo;
  final novo = '${novoId()}';
  await preferencias.setString('aparelho_id', novo);
  return novo;
}

final armazemRemotoProvider = FutureProvider<ArmazemRemoto>((ref) async {
  final usuario = ref.watch(sessaoProvider.select((s) => s.value?.usuario.id));
  if (usuario == null) throw StateError('Nenhuma conta conectada');
  return ArmazemFirestore(usuario, await idDoAparelho());
});

final sincronizadorProvider = FutureProvider<Sincronizador>(
  (ref) async => Sincronizador(
    ref.watch(bancoProvider),
    await ref.watch(armazemRemotoProvider.future),
  ),
);

class NuvemAoVivo {
  NuvemAoVivo(this.ref);

  final Ref ref;
  final _assinaturas = <StreamSubscription<List<MudancaRemota>>>[];
  var _fila = Future<void>.value();
  String? erro;

  Future<void> ligar() async {
    await desligar();
    if (ref.read(enviosProvider).parados) return;
    final sincronizador = await ref.read(sincronizadorProvider.future);
    final nome = ref.read(bancoNomeProvider);
    final preferencias = await SharedPreferences.getInstance();
    for (final tabela in tabelasSincronizadas) {
      final chave = 'nuvem_desde_${nome}_$tabela';
      final desde = DateTime.fromMillisecondsSinceEpoch(
        preferencias.getInt(chave) ?? 0,
      );
      _assinaturas.add(
        sincronizador.remoto
            .mudancas(tabela, desde)
            .listen(
              (mudancas) => _fila = _fila
                  .then((_) async {
                    final recente = await sincronizador.aplicar(
                      tabela,
                      mudancas,
                    );
                    if (recente != null) {
                      await preferencias.setInt(
                        chave,
                        recente.millisecondsSinceEpoch,
                      );
                    }
                  })
                  .catchError((Object falha) {
                    erro = '$falha';
                  }),
              onError: (Object falha) => erro = '$falha',
            ),
      );
    }
  }

  Future<void> desligar() async {
    for (final assinatura in _assinaturas) {
      await assinatura.cancel();
    }
    _assinaturas.clear();
  }

  /// Desliga e espera terminar o que já estava sendo gravado no banco.
  Future<void> parar() async {
    await desligar();
    await _fila;
  }
}

final nuvemAoVivoProvider = Provider<NuvemAoVivo>((ref) {
  ref.watch(bancoNomeProvider);
  final nuvem = NuvemAoVivo(ref);
  ref.onDispose(nuvem.desligar);
  return nuvem;
});

class UsoDaNuvem {
  const UsoDaNuvem({
    this.gravacoesHoje = 0,
    this.pendentes = 0,
    this.ultimoEnvio,
    this.erro,
  });

  final int gravacoesHoje;
  final int pendentes;
  final DateTime? ultimoEnvio;
  final String? erro;

  bool get limiteDoDia => gravacoesHoje >= limiteDiarioDeGravacoes;
}

class EnvioParaNuvem extends Notifier<UsoDaNuvem> {
  static const _dia = 'nuvem_dia';
  static const _gravacoes = 'nuvem_gravacoes';
  bool _enviando = false;

  @override
  UsoDaNuvem build() {
    ref.watch(bancoNomeProvider);
    return const UsoDaNuvem();
  }

  Future<int> _gravadasHoje(SharedPreferences preferencias, String hoje) async {
    if (preferencias.getString(_dia) != hoje) {
      await preferencias.setString(_dia, hoje);
      await preferencias.setInt(_gravacoes, 0);
    }
    return preferencias.getInt(_gravacoes) ?? 0;
  }

  Future<String?> enviar() async {
    String? erro;
    await ref.read(enviosProvider).enviar(() async => erro = await _enviar());
    return erro;
  }

  Future<String?> _enviar() async {
    if (_enviando) return null;
    _enviando = true;
    final agora = ref.read(agoraProvider)();
    final hoje = agora.toIso8601String().substring(0, 10);
    final preferencias = await SharedPreferences.getInstance();
    var gravadas = await _gravadasHoje(preferencias, hoje);
    String? erro;
    late final Sincronizador sincronizador;
    try {
      sincronizador = await ref.read(sincronizadorProvider.future);
      final enviouTudo = 'nuvem_enviou_tudo_${ref.read(bancoNomeProvider)}';
      if (preferencias.getBool(enviouTudo) != true) {
        await sincronizador.enfileirarTudo();
        await preferencias.setBool(enviouTudo, true);
      }
      final enviadas = await sincronizador.enviar(
        limite: limiteDiarioDeGravacoes - gravadas,
      );
      gravadas += enviadas;
      await preferencias.setInt(_gravacoes, gravadas);
    } on Exception catch (falha) {
      erro = falha.toString().contains('NOT_FOUND')
          ? 'O banco do Firestore ainda não foi criado no console.'
          : falha.toString().contains('PERMISSION_DENIED')
          ? 'O Firestore recusou: confira as regras de segurança.'
          : 'Sem conexão com a nuvem. Tenta de novo depois.';
    } finally {
      _enviando = false;
    }
    state = UsoDaNuvem(
      gravacoesHoje: gravadas,
      pendentes: erro == null
          ? await sincronizador.pendentes()
          : state.pendentes,
      ultimoEnvio: erro == null ? agora : state.ultimoEnvio,
      erro: erro,
    );
    return erro;
  }
}

final envioParaNuvemProvider = NotifierProvider<EnvioParaNuvem, UsoDaNuvem>(
  EnvioParaNuvem.new,
);

final tamanhoNaNuvemProvider = FutureProvider.autoDispose<int>(
  (ref) async =>
      (await ref.watch(sincronizadorProvider.future)).tamanhoEstimado(),
);
