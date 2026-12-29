import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../servicos/banco_da_conta.dart';
import '../servicos/convites.dart';
import '../servicos/exclusao.dart';
import 'envios.dart';
import 'extras.dart';
import 'provedores.dart';
import 'rotina.dart';

final dadosDaContaProvider = Provider<DadosDaConta>(
  (ref) => DadosNoFirestore(),
);

class ExclusaoDeConta {
  ExclusaoDeConta(this._ref);

  final Ref _ref;

  /// Apaga a nuvem, este aparelho e o login, nessa ordem: sem o login não dá
  /// mais para apagar a nuvem. Uma falha no meio permite tentar de novo.
  ///
  /// Devolve falso quando o e-mail continua na lista de convites.
  Future<bool> excluir() async {
    final sessao = _ref.read(sessaoProvider).value;
    if (sessao == null) throw StateError('Nenhuma conta conectada');
    final usuario = sessao.usuario;
    final autenticacao = _ref.read(autenticacaoProvider);
    final envios = _ref.read(enviosProvider);
    final acesso = _ref.read(acessoProvider).value;
    final banco = _ref.read(bancoProvider);
    final aoVivo = _ref.read(nuvemAoVivoProvider);

    // Primeiro de tudo: no navegador a janela do Google só abre logo após o
    // toque, e cancelar aqui não pode ter apagado nada.
    await autenticacao.confirmar();

    try {
      await envios.parar(usuario.id);
      await aoVivo.parar();
      await reenviarTudoDepois(sessao.nomeDoBanco);
      await _ref.read(dadosDaContaProvider).apagar(usuario.id);
      final conviteRemovido = await _removerConvite(usuario.email, acesso);

      await esvaziarBanco(banco);
      await _tentar(_ref.read(arquivosProvider).apagarCopias);
      await _tentar(_ref.read(avisosProvider).cancelar);
      await _tentar(
        () => _ref.read(widgetDaTelaProvider).atualizar((
          titulo: 'Avia!',
          detalhe: 'Entre na sua conta',
          proximas: '',
        )),
      );
      await esquecerConta(usuario.id, sessao.nomeDoBanco);
      _ref
        ..invalidate(driveAutomaticoProvider)
        ..invalidate(avisosAdiadosProvider);

      await autenticacao.excluir();
      await aposentarBancoDaConta(usuario.id);
      return conviteRemovido;
    } catch (_) {
      envios.liberar();
      rethrow;
    }
  }

  Future<bool> _removerConvite(String? email, Acesso? acesso) async {
    if (email == null || acesso == Acesso.semConvite) return true;
    // O convite de quem cuida do app só sai pelo console.
    if (acesso == Acesso.dono) return false;
    try {
      await _ref.read(convitesProvider).remover(email);
      return true;
    } on Exception catch (erro) {
      debugPrint('Falha ao remover o convite: $erro');
      return false;
    }
  }

  /// Passos que não podem impedir a exclusão.
  Future<void> _tentar(Future<void> Function() passo) async {
    try {
      await passo();
    } on Exception catch (erro) {
      debugPrint('Falha na limpeza: $erro');
    }
  }
}

final exclusaoDeContaProvider = Provider<ExclusaoDeConta>(ExclusaoDeConta.new);
