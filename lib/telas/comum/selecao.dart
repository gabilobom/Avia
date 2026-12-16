import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import 'whatsapp.dart';

/// As contas e cobranças marcadas com o dedo segurado.
class Selecao extends ChangeNotifier {
  final boletos = <int>{};
  final cobrancas = <int>{};

  int get quantas => boletos.length + cobrancas.length;
  bool get ativa => quantas > 0;

  void alternarBoleto(int id) => _alternar(boletos, id);
  void alternarCobranca(int id) => _alternar(cobrancas, id);

  void _alternar(Set<int> marcados, int id) {
    if (!marcados.remove(id)) marcados.add(id);
    notifyListeners();
  }

  void limpar() {
    boletos.clear();
    cobrancas.clear();
    notifyListeners();
  }

  /// Nulo fora de uma [AreaDeSelecao]: ali segurar o dedo não faz nada.
  static Selecao? de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_EscopoDaSelecao>()?.notifier;
}

class _EscopoDaSelecao extends InheritedNotifier<Selecao> {
  const _EscopoDaSelecao({required super.notifier, required super.child});
}

/// Envolve uma lista de lançamentos e mostra, enquanto houver algo marcado,
/// a barra para mandar tudo de uma vez no WhatsApp.
class AreaDeSelecao extends ConsumerStatefulWidget {
  const AreaDeSelecao({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AreaDeSelecao> createState() => _AreaDeSelecaoState();
}

class _AreaDeSelecaoState extends ConsumerState<AreaDeSelecao> {
  final _selecao = Selecao();

  @override
  void dispose() {
    _selecao.dispose();
    super.dispose();
  }

  Future<void> _compartilhar() async {
    final repositorio = ref.read(repositorioProvider);
    final boletos = [
      for (final b
          in ref.read(boletosProvider).value ?? const <BoletoDetalhado>[])
        if (_selecao.boletos.contains(b.boleto.id)) b,
    ]..sort((a, b) => a.boleto.vencimento.compareTo(b.boleto.vencimento));
    final cobrancas = [
      for (final c
          in ref.read(cobrancasProvider).value ?? const <CobrancaDetalhada>[])
        if (_selecao.cobrancas.contains(c.cobranca.id)) c,
    ]..sort((a, b) => a.cobranca.vencimento.compareTo(b.cobranca.vencimento));
    if (boletos.isEmpty && cobrancas.isEmpty) return _selecao.limpar();

    // Só dá para ir direto na conversa quando tudo é de uma pessoa só.
    final donos = {
      for (final b in boletos) b.responsavel,
      for (final c in cobrancas) c.pessoa,
    };
    final pessoa = donos.length == 1 && !(donos.single?.ehEu ?? true)
        ? donos.single
        : null;

    final abriu = await enviarNoWhatsApp(
      context,
      ref,
      mensagemDeBoletosEmLote(
        nome: pessoa?.nome,
        itens: boletos,
        cobrancas: cobrancas,
        chavePix: ref.read(chavesPixProvider).value?.firstOrNull?.chave,
      ),
      telefone: pessoa?.telefone,
    );
    if (!abriu || !mounted) return;
    if (!await perguntarSeEnviou(context)) return;
    final agora = DateTime.now();
    for (final b in boletos) {
      await repositorio.marcarBoletoEnviado(b.boleto.id, agora);
    }
    await repositorio.marcarCobrancasEnviadas([
      for (final c in cobrancas) c.cobranca.id,
    ], agora);
    if (mounted) _selecao.limpar();
  }

  @override
  Widget build(BuildContext context) {
    // Mantém a chave Pix carregada para a hora de montar a mensagem.
    ref.watch(chavesPixProvider);
    final cores = Theme.of(context).colorScheme;
    return _EscopoDaSelecao(
      notifier: _selecao,
      child: ListenableBuilder(
        listenable: _selecao,
        child: widget.child,
        builder: (context, child) => PopScope(
          // O "voltar" do celular desmarca antes de sair da tela.
          canPop: !_selecao.ativa,
          onPopInvokedWithResult: (saiu, _) {
            if (!saiu) _selecao.limpar();
          },
          child: Column(
            children: [
              Expanded(child: child!),
              if (_selecao.ativa)
                Material(
                  color: cores.secondaryContainer,
                  borderRadius: BorderRadius.circular(raioCartao),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Cancelar seleção',
                          onPressed: _selecao.limpar,
                          icon: const Icon(Icons.close),
                        ),
                        Expanded(
                          child: Text(
                            _selecao.quantas == 1
                                ? '1 selecionada'
                                : '${_selecao.quantas} selecionadas',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: _compartilhar,
                          icon: const Icon(Icons.send),
                          label: const Text('WhatsApp'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
