import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/situacao.dart';
import 'larguras.dart';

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

/// Título de uma seção dentro de uma lista. Era reimplementado em cada tela,
/// cada um com seu padding e seu estilo.
class TituloDeSecao extends StatelessWidget {
  const TituloDeSecao(this.texto, {super.key, this.nota});

  final String texto;

  /// Linha menor embaixo, para contagens e explicações curtas.
  final String? nota;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(texto, style: textos.titleLarge),
          if (nota case final nota?) Text(nota, style: textos.bodySmall),
        ],
      ),
    );
  }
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

  static const _logosClaras = [
    (Color(0xFFFCF2E5), 'assets/logo/avia-creme.png'),
    (Color(0xFFFFFFFF), 'assets/logo/avia-branco.png'),
    (Color(0xFF6BB6E8), 'assets/logo/avia-azul-claro.png'),
    (Color(0xFFEFA831), 'assets/logo/avia-dourado.png'),
    (Color(0xFFDF7426), 'assets/logo/avia-laranja.png'),
    (Color(0xFFC58A4A), 'assets/logo/avia-caramelo.png'),
  ];

  static const _logosEscuras = [
    (Color(0xFF5F2D15), 'assets/logo/avia-marrom.png'),
    (Color(0xFFD16022), 'assets/logo/avia-laranja.png'),
    (Color(0xFFB35334), 'assets/logo/avia-terracota.png'),
    (Color(0xFFC58A4A), 'assets/logo/avia-caramelo.png'),
    (Color(0xFFEFA831), 'assets/logo/avia-dourado.png'),
    (Color(0xFF5B6B36), 'assets/logo/avia-verde-oliva.png'),
    (Color(0xFF1D5E6B), 'assets/logo/avia-azul-petroleo.png'),
    (Color(0xFF1B2D5B), 'assets/logo/avia-azul-marinho.png'),
    (Color(0xFF51565D), 'assets/logo/avia-cinza-grafite.png'),
    (Color(0xFF1E1C1A), 'assets/logo/avia-preto.png'),
  ];

  static String _escolherLogo(ColorScheme cores) {
    final opcoes = cores.brightness == Brightness.dark
        ? _logosClaras
        : _logosEscuras;
    final alvo = cores.primary;
    var melhor = opcoes.first.$2;
    var menorDistancia = double.infinity;
    for (final (cor, caminho) in opcoes) {
      final dr = alvo.r - cor.r;
      final dg = alvo.g - cor.g;
      final db = alvo.b - cor.b;
      final distancia = dr * dr + dg * dg + db * db;
      if (distancia < menorDistancia) {
        menorDistancia = distancia;
        melhor = caminho;
      }
    }
    return melhor;
  }

  @override
  Widget build(BuildContext context) => Image.asset(
    _escolherLogo(Theme.of(context).colorScheme),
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
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final atencao = atencaoDe(tema);
    final (fundo, letra) = switch (tom) {
      Tom.neutro => (cores.secondaryContainer, cores.onSecondaryContainer),
      Tom.apagado => (cores.surfaceContainerHighest, cores.onSurfaceVariant),
      Tom.alerta => (cores.error, cores.onError),
      Tom.hoje => (cores.tertiary, cores.onTertiary),
      Tom.breve => (atencao.fundo, atencao.letra),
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
    required this.acoes,
    this.aoTocar,
    this.situacao,
    this.valor,
    this.riscarValor = true,
    this.icone,
    this.cor,
    this.aoDeslizar,
    this.rotuloDoDeslize = 'Pago',
    this.aoSegurar,
    this.selecionando = false,
    this.selecionado = false,
  });

  final VoidCallback? aoSegurar;

  /// Há lançamentos sendo marcados: os botões e o deslize ficam parados e o
  /// toque no cartão só marca ou desmarca.
  final bool selecionando;
  final bool selecionado;

  final VoidCallback? aoDeslizar;
  final String rotuloDoDeslize;

  final Color? cor;

  final DateTime vencimento;
  final DateTime hoje;
  final bool quitado;
  final String titulo;
  final String detalhes;

  /// O valor, já formatado, em destaque à direita do título: é o número que
  /// a pessoa procura ao correr a lista com o olho.
  final String? valor;

  /// Risca o valor do que está quitado. Movimento que já aconteceu e não tem
  /// o que quitar, como uma transferência, passa `false`.
  final bool riscarValor;

  /// Ícone no lugar do dia do mês, para movimento em que a data não é prazo.
  final IconData? icone;

  /// Nulo quando a situação é o estado normal e não há o que avisar.
  final String? situacao;
  final List<Widget> acoes;

  /// Nulo quando não há o que abrir: o cartão fica sem resposta ao toque em
  /// vez de dar o brilho de um toque que não faz nada.
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final prazo = quitado
        ? null
        : etiquetaDoPrazo(vencimento: vencimento, hoje: hoje);
    final etiquetas = [
      if (prazo != null) Etiqueta(prazo.$1, tom: prazo.$2),
      if (situacao case final situacao?)
        Etiqueta(situacao, tom: quitado ? Tom.apagado : Tom.neutro),
    ];
    // Parados, o toque num botão cai no cartão e marca.
    final botoes = [
      for (final acao in acoes)
        IgnorePointer(ignoring: selecionando, child: acao),
    ];
    final numero = valor == null
        ? null
        : Text(
            valor!,
            textAlign: TextAlign.end,
            style: tema.textTheme.titleMedium?.copyWith(
              color: quitado ? tema.colorScheme.onSurfaceVariant : null,
              decoration: quitado && riscarValor
                  ? TextDecoration.lineThrough
                  : null,
            ),
          );
    final quadro = Container(
      constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        // No cartão marcado o quadrado inverte, para não sumir
        // no fundo.
        color: selecionado
            ? tema.colorScheme.primary
            : tema.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(raioPequeno),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (selecionado)
            Icon(
              Icons.check,
              size: 22,
              color: tema.colorScheme.onPrimary,
              semanticLabel: 'Selecionada',
            )
          else if (icone case final icone?)
            Icon(icone, size: 22)
          else
            Text('${vencimento.day}', style: tema.textTheme.titleLarge),
          Text(
            nomeDoMes(vencimento).substring(0, 3),
            style: tema.textTheme.labelMedium?.copyWith(
              color: selecionado ? tema.colorScheme.onPrimary : null,
            ),
          ),
        ],
      ),
    );
    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: tema.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontVariations: const [FontVariation.weight(700)],
          ),
        ),
        if (detalhes.isNotEmpty)
          Text(
            detalhes,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
    final cartao = Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      color: selecionado ? tema.colorScheme.secondaryContainer : null,
      child: InkWell(
        onTap: aoTocar,
        onLongPress: aoSegurar,
        child: Container(
          decoration: switch (cor) {
            final Color faixa => BoxDecoration(
              border: Border(left: BorderSide(color: faixa, width: 6)),
            ),
            null => null,
          },
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (_, limites) => limites.maxWidth >= 560
                // Com largura sobrando, tudo numa linha só, como numa tabela:
                // o valor e os botões ficam na mesma posição em toda a lista.
                ? Row(
                    spacing: 16,
                    children: [
                      quadro,
                      Expanded(child: textos),
                      if (etiquetas.isNotEmpty)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: limites.maxWidth * 0.3,
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 6,
                            runSpacing: 4,
                            children: etiquetas,
                          ),
                        ),
                      if (numero != null)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: 104,
                            maxWidth: limites.maxWidth * 0.25,
                          ),
                          child: numero,
                        ),
                      if (botoes.isNotEmpty)
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 120),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.end,
                            spacing: 8,
                            children: botoes,
                          ),
                        ),
                    ],
                  )
                : Column(
                    spacing: 8,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          quadro,
                          Expanded(child: textos),
                          if (numero != null)
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: limites.maxWidth * 0.45,
                              ),
                              child: numero,
                            ),
                        ],
                      ),
                      if (etiquetas.isNotEmpty || botoes.isNotEmpty)
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: etiquetas,
                              ),
                            ),
                            ...botoes,
                          ],
                        ),
                    ],
                  ),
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
            borderRadius: BorderRadius.circular(raioCartao),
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
      direction: selecionando
          ? DismissDirection.none
          : DismissDirection.horizontal,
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
          aoTocar?.call();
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

Future<void> abrirTela(BuildContext context, Widget tela) =>
    Navigator.of(context).push(rotaDaTela(context, tela));

class Formulario extends StatelessWidget {
  const Formulario({
    super.key,
    required this.titulo,
    required this.chave,
    required this.campos,
    required this.aoSalvar,
    this.avancados = const [],
    this.rotuloDosAvancados = 'Mais detalhes',
    this.avancadosAbertos = false,
    this.antesDeSalvar,
    this.aoExcluir,
  });

  final String titulo;
  final GlobalKey<FormState> chave;
  final List<Widget> campos;

  /// O que quase nunca muda: fica recolhido no fim, para a tela abrir só com
  /// o que precisa ser preenchido.
  final List<Widget> avancados;
  final String rotuloDosAvancados;

  /// Já abertos quando algum deles está preenchido: esconder o que a pessoa
  /// escreveu seria pior que mostrar tudo.
  final bool avancadosAbertos;

  final Future<void> Function() aoSalvar;
  final Future<bool> Function()? antesDeSalvar;
  final VoidCallback? aoExcluir;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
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
                if (avancados.isNotEmpty)
                  Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      shape: const Border(),
                      initiallyExpanded: avancadosAbertos,
                      // Os campos continuam no formulário mesmo recolhidos:
                      // senão o que foi digitado deixa de ser validado.
                      maintainState: true,
                      title: Text(rotuloDosAvancados),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final campo in avancados)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: campo,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      // Salvar fixo: num formulário longo ele nascia fora da tela e obrigava
      // a rolar tudo para terminar.
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cores.surface,
          border: Border(top: BorderSide(color: cores.outlineVariant)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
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
          ),
        ),
      ),
    );
  }
}
