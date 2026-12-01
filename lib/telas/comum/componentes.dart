import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/situacao.dart';

class Carregado<T> extends StatelessWidget {
  const Carregado({super.key, required this.valor, required this.construir});

  final AsyncValue<T> valor;
  final Widget Function(T dados) construir;

  @override
  Widget build(BuildContext context) => valor.when(
    data: construir,
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (erro, _) {
      debugPrint('Falha ao carregar: $erro');
      return const Vazio('Não foi possível carregar os dados.');
    },
  );
}

class Vazio extends StatelessWidget {
  const Vazio(this.mensagem, {super.key});

  final String mensagem;

  @override
  Widget build(BuildContext context) => Center(
    child: Card(
      margin: const EdgeInsets.all(24),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(mensagem, textAlign: TextAlign.center),
      ),
    ),
  );
}

class Cabecalho extends StatelessWidget implements PreferredSizeWidget {
  const Cabecalho({
    super.key,
    required this.titulo,
    required this.subtitulo,
    this.acoes,
  });

  final List<Widget>? acoes;

  final String titulo;
  final String subtitulo;

  @override
  Size get preferredSize => const Size.fromHeight(88);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return AppBar(
      toolbarHeight: preferredSize.height,
      actions: acoes,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo),
          Text(
            subtitulo,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class LogoAvia extends StatelessWidget {
  const LogoAvia({super.key, this.altura = 40});

  final double altura;

  @override
  Widget build(BuildContext context) => Image.asset(
    Theme.of(context).brightness == Brightness.dark
        ? 'assets/logo/avia-escura.png'
        : 'assets/logo/avia.png',
    height: altura,
    semanticLabel: 'Avia!',
  );
}

class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.tom = Tom.neutro});

  final String texto;
  final Tom tom;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final (fundo, letra) = switch (tom) {
      Tom.neutro => (cores.secondaryContainer, cores.onSecondaryContainer),
      Tom.apagado => (cores.surfaceContainerHighest, cores.onSurfaceVariant),
      Tom.alerta => (cores.error, cores.onError),
      Tom.hoje => (cores.tertiary, cores.onTertiary),
      Tom.breve => (ouro, marromEscuro),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: ShapeDecoration(color: fundo, shape: const StadiumBorder()),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: letra, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class CartaoDeLancamento extends StatelessWidget {
  const CartaoDeLancamento({
    super.key,
    required this.vencimento,
    required this.hoje,
    required this.quitado,
    required this.titulo,
    required this.detalhes,
    required this.situacao,
    required this.acoes,
    required this.aoTocar,
    this.cor,
    this.aoDeslizar,
    this.rotuloDoDeslize = 'Pago',
  });

  final VoidCallback? aoDeslizar;
  final String rotuloDoDeslize;

  final Color? cor;

  final DateTime vencimento;
  final DateTime hoje;
  final bool quitado;
  final String titulo;
  final String detalhes;
  final String situacao;
  final List<Widget> acoes;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final prazo = quitado
        ? null
        : etiquetaDoPrazo(vencimento: vencimento, hoje: hoje);
    final cartao = Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Container(
          decoration: switch (cor) {
            final Color faixa => BoxDecoration(
              border: Border(left: BorderSide(color: faixa, width: 6)),
            ),
            null => null,
          },
          padding: const EdgeInsets.all(12),
          child: Column(
            spacing: 8,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 56,
                      minHeight: 56,
                    ),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: tema.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${vencimento.day}',
                          style: tema.textTheme.titleLarge,
                        ),
                        Text(
                          nomeDoMes(vencimento).substring(0, 3),
                          style: tema.textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: tema.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation.weight(700)],
                          ),
                        ),
                        Text(
                          detalhes,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (prazo != null) Etiqueta(prazo.$1, tom: prazo.$2),
                        Etiqueta(
                          situacao,
                          tom: quitado ? Tom.apagado : Tom.neutro,
                        ),
                      ],
                    ),
                  ),
                  ...acoes,
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final deslizar = aoDeslizar;
    if (deslizar == null) return cartao;
    Widget fundo(Color cor, IconData icone, String rotulo, Alignment lado) =>
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: lado,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [Icon(icone), Text(rotulo)],
          ),
        );
    return Dismissible(
      key: ValueKey('deslize $titulo $vencimento $detalhes'),
      background: fundo(
        tema.colorScheme.secondaryContainer,
        quitado ? Icons.undo : Icons.check_circle,
        quitado ? 'Desfazer' : rotuloDoDeslize,
        Alignment.centerLeft,
      ),
      secondaryBackground: fundo(
        tema.colorScheme.surfaceContainerHighest,
        Icons.edit,
        'Abrir',
        Alignment.centerRight,
      ),
      confirmDismiss: (direcao) async {
        if (direcao == DismissDirection.startToEnd) {
          deslizar();
        } else {
          aoTocar();
        }
        return false;
      },
      child: cartao,
    );
  }
}

class CampoData extends StatelessWidget {
  const CampoData({
    super.key,
    required this.rotulo,
    required this.data,
    required this.aoMudar,
  });

  final String rotulo;
  final DateTime? data;
  final ValueChanged<DateTime> aoMudar;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: ValueKey(data),
      initialValue: data,
      validator: (valor) => valor == null ? 'Escolha a data' : null,
      builder: (campo) => InkWell(
        onTap: () async {
          final escolhida = await showDatePicker(
            context: context,
            initialDate: data ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
          );
          if (escolhida != null) aoMudar(somenteDia(escolhida));
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: rotulo,
            errorText: campo.errorText,
            suffixIcon: const Icon(Icons.calendar_today),
          ),
          child: Text(
            data == null ? 'Toque para escolher' : formatarData(data!),
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmarExclusao(BuildContext context, String mensagem) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('Excluir?'),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return resposta ?? false;
}

void avisarComDesfazer(
  ScaffoldMessengerState mensageiro,
  String mensagem,
  VoidCallback desfazer,
) {
  mensageiro
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensagem),
        persist: false,
        action: SnackBarAction(label: 'Desfazer', onPressed: desfazer),
      ),
    );
}

void abrirTela(BuildContext context, Widget tela) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
}

class Formulario extends StatelessWidget {
  const Formulario({
    super.key,
    required this.titulo,
    required this.chave,
    required this.campos,
    required this.aoSalvar,
    this.antesDeSalvar,
    this.aoExcluir,
  });

  final String titulo;
  final GlobalKey<FormState> chave;
  final List<Widget> campos;
  final Future<void> Function() aoSalvar;
  final Future<bool> Function()? antesDeSalvar;
  final VoidCallback? aoExcluir;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        actions: [
          if (aoExcluir != null)
            IconButton(
              tooltip: 'Excluir',
              onPressed: aoExcluir,
              icon: const Icon(Icons.delete),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: chave,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                ...campos,
                FilledButton(
                  onPressed: () async {
                    if (!chave.currentState!.validate()) return;
                    final navegador = Navigator.of(context);
                    final confirmar = antesDeSalvar;
                    if (confirmar != null && !await confirmar()) return;
                    await aoSalvar();
                    navegador.pop();
                  },
                  child: const Text('Salvar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
