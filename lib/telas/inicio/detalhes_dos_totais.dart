import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dominio/mensagens.dart';
import '../../servicos/parcelas_compartilhadas.dart';
import '../boletos/item_boleto.dart';
import '../cobrancas/item_cobranca.dart';
import '../contas/item_entrada.dart';
import '../comum/componentes.dart';
import '../comum/valores.dart';
import 'resumo_do_inicio.dart';

/// Moldura das telas que abrem ao tocar num total do Início: o mesmo número
/// grande em destaque e, abaixo, os itens que o formaram.
class _Detalhe extends StatelessWidget {
  const _Detalhe({
    required this.titulo,
    required this.mes,
    required this.total,
    required this.explicacao,
    required this.itens,
    this.negativo = false,
  });

  final String titulo;
  final DateTime mes;
  final String total;
  final String explicacao;
  final List<Widget> itens;
  final bool negativo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Scaffold(
      appBar: Cabecalho(titulo: titulo, subtitulo: nomeDoMes(mes)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      total,
                      style: tema.textTheme.headlineMedium?.copyWith(
                        color: negativo ? cores.error : cores.onSurface,
                      ),
                    ),
                  ),
                  Text(explicacao, style: tema.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          ...itens,
        ],
      ),
    );
  }
}

class _Nada extends StatelessWidget {
  const _Nada(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Text(texto, textAlign: TextAlign.center),
  );
}

/// Os itens que formam o "A receber no mês": cobranças em aberto e as
/// entradas do mês que ainda não caíram na conta.
class TelaAReceberDoMes extends ConsumerWidget {
  const TelaAReceberDoMes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesProvider);
    final dados = ref.watch(resumoDoInicioProvider);
    return Carregado(
      valor: dados,
      construir: (dados) {
        final resumo = dados.resumo;
        final cobrancas = resumo.cobrancasAReceber;
        final entradas = resumo.entradasAReceber;
        final recebidas = [...resumo.entradasRecebidas];
        final cobradas = resumo.cobrancasRecebidas;
        return _Detalhe(
          titulo: 'A receber no mês',
          mes: mes,
          total: mostrarCentavos(resumo.aReceberNoMes),
          explicacao: [
            'O que você ainda espera receber em ${nomeDoMes(mes)}: '
                'cobranças em aberto mais salário e outras entradas que '
                'não caíram na conta.',
            if (resumo.recebidoNoMes > 0)
              '${mostrarCentavos(resumo.recebidoNoMes)} já caíram na conta '
                  'neste mês e por isso saíram deste total.',
          ].join(' '),
          itens: [
            if (cobrancas.isEmpty && entradas.isEmpty)
              const _Nada('Nada a receber neste mês.'),
            if (cobrancas.isNotEmpty) ...[
              TituloDeSecao(
                'Cobranças',
                nota:
                    '${cobrancas.length} em aberto · '
                    '${mostrarCentavos(resumo.aReceberNoMes - resumo.entradasNoMes)}',
              ),
              for (final item in cobrancas) ItemCobranca(item),
            ],
            if (entradas.isNotEmpty) ...[
              TituloDeSecao(
                'Salário e entradas',
                nota: mostrarCentavos(resumo.entradasNoMes),
              ),
              for (final entrada in entradas) ItemEntrada(entrada),
            ],
            if (recebidas.isNotEmpty || cobradas.isNotEmpty) ...[
              TituloDeSecao(
                'Já recebido neste mês',
                nota:
                    'Fora do total acima · '
                    '${mostrarCentavos(resumo.recebidoNoMes)}',
              ),
              for (final item in cobradas) ItemCobranca(item),
              for (final entrada in recebidas) ItemEntrada(entrada),
            ],
          ],
        );
      },
    );
  }
}

/// Os boletos e parcelas que formam o "A pagar no mês".
class TelaAPagarDoMes extends ConsumerWidget {
  const TelaAPagarDoMes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesProvider);
    final dados = ref.watch(resumoDoInicioProvider);
    return Carregado(
      valor: dados,
      construir: (dados) {
        final resumo = dados.resumo;
        final boletos = resumo.boletosAPagar;
        final compartilhadas = resumo.compartilhadasAPagar;
        final semValor = resumo.boletosSemValorNoMes;
        return _Detalhe(
          titulo: 'A pagar no mês',
          mes: mes,
          total: mostrarCentavos(resumo.totalDoMes),
          explicacao:
              'Só o que sai do seu dinheiro em ${nomeDoMes(mes)}. Contas que '
              'outra pessoa arca ficam de fora deste total.',
          itens: [
            if (boletos.isEmpty && compartilhadas.isEmpty && semValor.isEmpty)
              const _Nada('Nada a pagar neste mês.'),
            if (boletos.isNotEmpty) ...[
              TituloDeSecao(
                'Boletos e faturas',
                nota: '${boletos.length} em aberto',
              ),
              for (final item in boletos) ItemBoleto(item),
            ],
            if (compartilhadas.isNotEmpty) ...[
              const TituloDeSecao(
                'Compartilhadas com você',
                nota: 'Parcelas que outra pessoa lançou no seu nome',
              ),
              for (final item in compartilhadas) _ItemCompartilhada(item),
            ],
            if (semValor.isNotEmpty) ...[
              const TituloDeSecao(
                'Sem valor informado',
                nota: 'Ainda não entram no total porque falta o valor',
              ),
              for (final item in semValor) ItemBoleto(item),
            ],
          ],
        );
      },
    );
  }
}

class _ItemCompartilhada extends ConsumerWidget {
  const _ItemCompartilhada(this.item);

  final ParcelaCompartilhada item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CartaoDeLancamento(
    vencimento: item.vencimento,
    hoje: ref.watch(hojeProvider),
    quitado: item.quitada,
    icone: Icons.receipt_long,
    titulo: item.titulo,
    valor: mostrarCentavos(item.saldo),
    detalhes: 'De ${item.credorNome}',
    situacao: item.avisada ? 'Você avisou que pagou' : null,
    // Dar baixa é de quem cobrou; aqui é só conferência.
    acoes: const [],
  );
}

/// De onde vem a sobra do mês, linha por linha.
class TelaSobraDoMes extends ConsumerWidget {
  const TelaSobraDoMes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesProvider);
    final f = ref.watch(financasDoInicioProvider);
    if (f == null) {
      return Scaffold(
        appBar: Cabecalho(titulo: 'Sobra do mês', subtitulo: nomeDoMes(mes)),
        body: const Vazio(
          'A sobra é sempre a sua. Escolha Todos ou Eu no filtro para ver.',
        ),
      );
    }
    final linhas = <(String, int, bool)>[
      ('Entradas do mês', f.entradas, false),
      ('Meus boletos', -f.meusBoletos, true),
      ('Minha parte do cartão', -f.minhaParteNoCartao, true),
      if (f.minhaParteNosRateios != 0)
        ('Minha parte dos rateios', -f.minhaParteNosRateios, true),
    ];
    return _Detalhe(
      titulo: 'Sobra do mês',
      mes: mes,
      total: f.saldoPrevisto < 0
          ? '-${mostrarCentavos(-f.saldoPrevisto)}'
          : '+${mostrarCentavos(f.saldoPrevisto)}',
      negativo: f.saldoPrevisto < 0,
      explicacao:
          'O que sobra das entradas de ${nomeDoMes(mes)} depois de tudo que '
          'sai do seu dinheiro, pago ou não.',
      itens: [
        const TituloDeSecao('Como chega nesse número'),
        _Conta(linhas: linhas, total: ('Sobra', f.saldoPrevisto)),
        if (f.guardado != 0)
          _Conta(
            titulo: 'Reservas',
            linhas: [
              if (f.guardado > 0)
                ('Guardado em reservas', -f.guardado, true)
              else
                ('Retirado de reservas', -f.guardado, false),
            ],
            total: f.guardado > 0 ? ('Sobra livre', f.sobraLivre) : null,
          ),
        _Conta(
          titulo: 'Já aconteceu de fato',
          linhas: [
            ('Entradas recebidas', f.entradasRecebidas, false),
            ('Recebido de cobranças', f.recebidoNoMes, false),
            ('Boletos pagos', -f.boletosPagos, true),
            ('Faturas pagas', -f.faturaPaga, true),
          ],
          total: ('Saldo realizado', f.saldoRealizado),
        ),
      ],
    );
  }
}

class _Conta extends StatelessWidget {
  const _Conta({required this.linhas, this.titulo, this.total});

  final String? titulo;
  final List<(String, int, bool)> linhas;
  final (String, int)? total;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    String valor(int centavos) => centavos < 0
        ? '-${mostrarCentavos(-centavos)}'
        : mostrarCentavos(centavos);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (titulo != null)
              Text(titulo!, style: tema.textTheme.titleMedium),
            for (final (nome, centavos, sai) in linhas)
              Row(
                spacing: 8,
                children: [
                  Expanded(child: Text(nome)),
                  Text(
                    valor(centavos),
                    style: tema.textTheme.titleSmall?.copyWith(
                      color: sai ? tema.colorScheme.onSurfaceVariant : null,
                    ),
                  ),
                ],
              ),
            if (total case (final String nome, final int centavos)) ...[
              const Divider(height: 8),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(nome, style: tema.textTheme.titleMedium),
                  ),
                  Text(
                    valor(centavos),
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: centavos < 0 ? tema.colorScheme.error : null,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
