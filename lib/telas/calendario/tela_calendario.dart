import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../comum/larguras.dart';
import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../dominio/contas.dart';
import '../../dominio/modelos.dart';
import '../../servicos/parcelas_compartilhadas.dart';
import '../boletos/item_boleto.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/seletor_de_mes.dart';
import '../contas/item_compartilhada.dart';

const _diasDaSemana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

class TelaCalendario extends StatelessWidget {
  const TelaCalendario({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Calendário')),
    body: const SafeArea(child: CalendarioDoMes()),
  );
}

class CalendarioDoMes extends ConsumerStatefulWidget {
  const CalendarioDoMes({super.key})
    : embutido = false,
      boletos = null,
      cobrancas = null,
      compartilhadas = const [];

  /// Dentro de uma tela que já rola e já tem o seletor de mês, só com as
  /// contas que ela escolheu mostrar.
  const CalendarioDoMes.embutido({
    super.key,
    required List<BoletoDetalhado> this.boletos,
    required List<CobrancaDetalhada> this.cobrancas,
    required this.compartilhadas,
  }) : embutido = true;

  final bool embutido;
  final List<BoletoDetalhado>? boletos;
  final List<CobrancaDetalhada>? cobrancas;
  final List<ParcelaCompartilhada> compartilhadas;

  @override
  ConsumerState<CalendarioDoMes> createState() => _CalendarioDoMesState();
}

class _CalendarioDoMesState extends ConsumerState<CalendarioDoMes> {
  DateTime? _dia;

  @override
  Widget build(BuildContext context) {
    final mes = ref.watch(mesProvider);
    final hoje = ref.watch(hojeProvider);
    final boletos =
        widget.boletos ??
        ref.watch(boletosProvider).value ??
        const <BoletoDetalhado>[];
    final cobrancas =
        widget.cobrancas ??
        ref.watch(cobrancasProvider).value ??
        const <CobrancaDetalhada>[];
    final cores = Theme.of(context).colorScheme;
    bool doMes(DateTime d) => d.year == mes.year && d.month == mes.month;
    final porDia = <int, ({int valor, bool aberto})>{};
    void marcar(DateTime data, int valor, bool aberto) {
      if (!doMes(data)) return;
      final atual = porDia[data.day];
      porDia[data.day] = (
        valor: (atual?.valor ?? 0) + valor,
        aberto: (atual?.aberto ?? false) || aberto,
      );
    }

    for (final b in boletos) {
      marcar(
        b.boleto.vencimento,
        valorQueSaiu(b.boleto),
        b.boleto.pagoEm == null,
      );
    }
    for (final c in cobrancas) {
      marcar(c.cobranca.vencimento, c.cobranca.valor, c.saldo > 0);
    }
    for (final p in widget.compartilhadas) {
      marcar(p.vencimento, p.valor, !p.quitada);
    }
    final dias = DateTime(mes.year, mes.month + 1, 0).day;
    final vazios = DateTime(mes.year, mes.month).weekday % 7;
    final escolhido = _dia != null && doMes(_dia!) ? _dia : null;
    final itens = escolhido == null
        ? const <Widget>[]
        : [
            for (final b in boletos)
              if (b.boleto.vencimento == escolhido) ItemBoleto(b),
            for (final c in cobrancas)
              if (c.cobranca.vencimento == escolhido) ItemCobranca(c),
            for (final p in widget.compartilhadas)
              if (p.vencimento == escolhido) ItemCompartilhada(p),
          ];

    final filhos = [
      if (!widget.embutido) const SeletorDeMes(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LarguraMaxima(
          560,
          child: GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.8,
            children: [
              for (final letra in _diasDaSemana)
                Center(
                  child: Text(
                    letra,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              for (var i = 0; i < vazios; i++) const SizedBox.shrink(),
              for (var dia = 1; dia <= dias; dia++)
                _Dia(
                  dia: dia,
                  marca: porDia[dia],
                  ehHoje: DateTime(mes.year, mes.month, dia) == hoje,
                  atrasado:
                      (porDia[dia]?.aberto ?? false) &&
                      DateTime(mes.year, mes.month, dia).isBefore(hoje),
                  selecionado: escolhido?.day == dia,
                  cores: cores,
                  aoTocar: () =>
                      setState(() => _dia = DateTime(mes.year, mes.month, dia)),
                ),
            ],
          ),
        ),
      ),
      if (escolhido == null)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Toque em um dia para ver as contas.',
            textAlign: TextAlign.center,
          ),
        )
      else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            formatarData(escolhido),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (itens.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Nada neste dia.'),
          ),
        ...itens,
      ],
      const SizedBox(height: 24),
    ];
    return widget.embutido
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: filhos,
          )
        : ListView(children: filhos);
  }
}

class _Dia extends StatelessWidget {
  const _Dia({
    required this.dia,
    required this.marca,
    required this.ehHoje,
    required this.atrasado,
    required this.selecionado,
    required this.cores,
    required this.aoTocar,
  });

  final int dia;
  final ({int valor, bool aberto})? marca;
  final bool ehHoje;
  final bool atrasado;
  final bool selecionado;
  final ColorScheme cores;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final marca = this.marca;
    final ponto = marca == null
        ? null
        : atrasado
        ? cores.error
        : marca.aberto
        ? cores.tertiary
        : cores.outline;
    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(raioPequeno),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: selecionado ? cores.primary : null,
          border: ehHoje ? Border.all(color: cores.tertiary, width: 2) : null,
          borderRadius: BorderRadius.circular(raioPequeno),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$dia',
              style: TextStyle(
                color: selecionado ? cores.onPrimary : null,
                fontWeight: marca == null ? null : FontWeight.w700,
              ),
            ),
            if (ponto != null)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(color: ponto, shape: BoxShape.circle),
              ),
            if (marca != null && marca.valor > 0)
              FittedBox(
                child: Text(
                  mostrarCentavos(marca.valor).replaceAll(',00', ''),
                  style: TextStyle(
                    fontSize: 9,
                    color: selecionado ? cores.onPrimary : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
