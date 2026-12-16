import '../servicos/web.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/datas.dart';
import '../dados/banco.dart';
import '../dados/repositorio.dart';
import '../dominio/estratificacao.dart';
import '../dominio/modelos.dart';
import '../servicos/aparelho.dart';
import '../servicos/autenticacao.dart';
import '../servicos/banco_da_conta.dart';
import '../servicos/convites.dart';
import '../servicos/parcelas_compartilhadas.dart';

class ModoDoTema extends Notifier<ThemeMode> {
  static const _chave = 'tema';

  @override
  ThemeMode build() {
    _carregar();
    return ThemeMode.system;
  }

  Future<void> _carregar() async {
    final preferencias = await SharedPreferences.getInstance();
    final salvo = preferencias.getString(_chave);
    if (!ref.mounted || salvo == null) return;
    state = ThemeMode.values.asNameMap()[salvo] ?? ThemeMode.system;
  }

  Future<void> escolher(ThemeMode modo) async {
    state = modo;
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(_chave, modo.name);
  }
}

class CorDoTema extends Notifier<int?> {
  static const _chave = 'tema_cor';

  @override
  int? build() {
    _carregar();
    return null;
  }

  Future<void> _carregar() async {
    final preferencias = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    state = preferencias.getInt(_chave);
  }

  Future<void> escolher(int? cor) async {
    state = cor;
    final preferencias = await SharedPreferences.getInstance();
    if (cor == null) {
      await preferencias.remove(_chave);
    } else {
      await preferencias.setInt(_chave, cor);
    }
  }
}

final corDoTemaProvider = NotifierProvider<CorDoTema, int?>(CorDoTema.new);

final modoDoTemaProvider = NotifierProvider<ModoDoTema, ThemeMode>(
  ModoDoTema.new,
);

final autenticacaoProvider = Provider<Autenticacao>(
  (ref) => kIsWeb ? AutenticacaoDaWeb() : AutenticacaoGoogle(),
);

typedef Sessao = ({Usuario usuario, String nomeDoBanco});

final sessaoProvider = StreamProvider<Sessao?>(
  (ref) => ref
      .watch(autenticacaoProvider)
      .mudancas
      .asyncMap(
        (usuario) async => usuario == null
            ? null
            : (
                usuario: usuario,
                nomeDoBanco: await nomeDoBancoDaConta(usuario.id),
              ),
      ),
);

final convitesProvider = Provider<Convites>((ref) => ConvitesDoFirestore());

final acessoProvider = FutureProvider<Acesso>((ref) async {
  final usuario = await ref.watch(
    sessaoProvider.selectAsync((sessao) => sessao?.usuario),
  );
  final email = usuario?.email;
  if (usuario == null || email == null) return Acesso.semConvite;
  final chave = 'acesso_${usuario.id}';
  final preferencias = await SharedPreferences.getInstance();
  try {
    final acesso = await ref.read(convitesProvider).verificar(email);
    if (acesso == Acesso.semConvite) {
      await preferencias.remove(chave);
    } else {
      await preferencias.setString(chave, acesso.name);
    }
    return acesso;
  } on Exception {
    final guardado = preferencias.getString(chave);
    final acesso = Acesso.values.where((a) => a.name == guardado).firstOrNull;
    if (acesso == null || acesso == Acesso.semConvite) rethrow;
    return acesso;
  }
});

final convidadosProvider = StreamProvider<List<Convidado>>(
  (ref) => ref.watch(convitesProvider).convidados(),
);

final bancoNomeProvider = Provider<String?>(
  (ref) =>
      ref.watch(sessaoProvider.select((sessao) => sessao.value?.nomeDoBanco)),
);

final bancoProvider = Provider<Banco>((ref) {
  final nome = ref.watch(bancoNomeProvider);
  if (nome == null) throw StateError('Nenhuma conta conectada');
  final banco = Banco.noAparelho(nome);
  ref.onDispose(banco.close);
  return banco;
});

final repositorioProvider = Provider(
  (ref) => Repositorio(ref.watch(bancoProvider)),
);

class Hoje extends Notifier<DateTime> {
  @override
  DateTime build() => somenteDia(DateTime.now());

  void atualizar() => state = somenteDia(DateTime.now());
}

final hojeProvider = NotifierProvider<Hoje, DateTime>(Hoje.new);

class MesSelecionado extends Notifier<DateTime> {
  @override
  DateTime build() {
    final hoje = ref.watch(hojeProvider);
    return DateTime(hoje.year, hoje.month);
  }

  void escolher(DateTime mes) => state = DateTime(mes.year, mes.month);
}

final mesProvider = NotifierProvider<MesSelecionado, DateTime>(
  MesSelecionado.new,
);

final pessoasProvider = StreamProvider<List<Pessoa>>(
  (ref) => ref.watch(repositorioProvider).observarPessoas(),
);

final boletosProvider = StreamProvider<List<BoletoDetalhado>>(
  (ref) => ref.watch(repositorioProvider).observarBoletos(),
);

final chavesPixProvider = StreamProvider<List<ChavePix>>(
  (ref) => ref.watch(repositorioProvider).observarChaves(),
);

final abrirLinkProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (link) => launchUrl(link, mode: LaunchMode.externalApplication),
);

final recorrenciasProvider = StreamProvider<List<Recorrencia>>(
  (ref) => ref.watch(repositorioProvider).observarRecorrencias(),
);

final gruposProvider = StreamProvider<List<GrupoComMembros>>(
  (ref) => ref.watch(repositorioProvider).observarGrupos(),
);

final gastosDeGrupoProvider = StreamProvider<List<Compra>>(
  (ref) => ref.watch(repositorioProvider).observarGastosDeGrupo(),
);

final reservasProvider = StreamProvider<List<ReservaComSaldo>>(
  (ref) => ref.watch(repositorioProvider).observarReservas(),
);

final movimentosDeReservaProvider = StreamProvider<List<MovimentoDeReserva>>(
  (ref) => ref.watch(repositorioProvider).observarMovimentosDeReserva(),
);

final transferenciasProvider = StreamProvider<List<TransferenciaDeConta>>(
  (ref) => ref.watch(repositorioProvider).observarTransferencias(),
);

final pagamentosDeGrupoProvider = StreamProvider<List<PagamentoComPartes>>(
  (ref) => ref.watch(repositorioProvider).observarPagamentosDeGrupo(),
);

final cartoesProvider = StreamProvider<List<CartaoDeCredito>>(
  (ref) => ref.watch(repositorioProvider).observarCartoes(),
);

final parcelasDoCartaoProvider =
    StreamProvider.family<List<ParcelaDoCartao>, int>(
      (ref, cartaoId) =>
          ref.watch(repositorioProvider).observarParcelasDoCartao(cartaoId),
    );

final contasBancariasProvider = StreamProvider<List<ContaBancaria>>(
  (ref) => ref.watch(repositorioProvider).observarContasBancarias(),
);

final investimentosProvider = StreamProvider<List<Investimento>>(
  (ref) => ref.watch(repositorioProvider).observarInvestimentos(),
);

final movimentosDeInvestimentoProvider =
    StreamProvider<List<MovimentoDeInvestimento>>(
      (ref) =>
          ref.watch(repositorioProvider).observarMovimentosDeInvestimento(),
    );

final valoresDeInvestimentoProvider = StreamProvider<List<ValorDeInvestimento>>(
  (ref) => ref.watch(repositorioProvider).observarValoresDeInvestimento(),
);

final categoriasProvider = StreamProvider<List<Categoria>>(
  (ref) => ref.watch(repositorioProvider).observarCategorias(),
);

final entradasProvider = StreamProvider<List<Entrada>>(
  (ref) => ref.watch(repositorioProvider).observarEntradas(),
);

final recebimentosProvider = StreamProvider<List<Recebimento>>(
  (ref) => ref.watch(repositorioProvider).observarRecebimentos(),
);

final parcelasProvider = StreamProvider<List<ParcelaDaCompra>>(
  (ref) => ref.watch(repositorioProvider).observarParcelas(),
);

typedef DonoDosAnexos = ({int? boletoId, int? cobrancaId});

final anexosProvider = StreamProvider.autoDispose
    .family<List<Anexo>, DonoDosAnexos>(
      (ref, dono) => ref
          .watch(repositorioProvider)
          .observarAnexos(boletoId: dono.boletoId, cobrancaId: dono.cobrancaId),
    );

final aparelhoProvider = Provider<Aparelho>(
  (ref) => kIsWeb ? AparelhoDaWeb() : AparelhoAndroid(),
);

final versaoProvider = FutureProvider<String>(
  (ref) => ref.watch(aparelhoProvider).versao(),
);

final cobrancasProvider = StreamProvider<List<CobrancaDetalhada>>(
  (ref) => ref.watch(repositorioProvider).observarCobrancas(),
);

final canalCompartilhadoProvider = Provider<CanalCompartilhado>(
  (ref) => CanalCompartilhadoFirestore(),
);

/// Parcelas que eu cobrei e que a pessoa já avisou que pagou.
final parcelasAvisadasProvider = StreamProvider<List<ParcelaCompartilhada>>((
  ref,
) {
  final id = ref.watch(sessaoProvider.select((s) => s.value?.usuario.id));
  if (id == null || id.trim().isEmpty) return Stream.value(const []);
  return ref.watch(canalCompartilhadoProvider).avisadas(id);
});

final parcelasRecebidasProvider = StreamProvider<List<ParcelaCompartilhada>>((
  ref,
) {
  final email = ref.watch(sessaoProvider.select((s) => s.value?.usuario.email));
  if (email == null || email.trim().isEmpty) return Stream.value(const []);
  return ref.watch(canalCompartilhadoProvider).recebidas(email);
});
