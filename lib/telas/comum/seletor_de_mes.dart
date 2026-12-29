import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dominio/mensagens.dart';
import 'larguras.dart';

class SeletorDeMes extends ConsumerWidget {
  const SeletorDeMes({super.key});

  Future<void> _escolher(
    BuildContext context,
    WidgetRef ref,
    DateTime atual,
  ) async {
    final escolhido = await showDialog<DateTime>(
      context: context,
      builder: (_) => _DialogoDeMes(atual),
    );
    if (escolhido != null) {
      ref.read(mesProvider.notifier).escolher(escolhido);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesProvider);
    final hoje = ref.watch(hojeProvider);
    final ehAtual = mes.year == hoje.year && mes.month == hoje.month;
    final controle = ref.read(mesProvider.notifier);
    final larga = telaLarga(context);
    final seletor = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mês anterior',
              onPressed: () =>
                  controle.escolher(DateTime(mes.year, mes.month - 1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: TextButton.icon(
                onPressed: () => _escolher(context, ref, mes),
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  '${nomeDoMes(mes)} de ${mes.year}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Próximo mês',
              onPressed: () =>
                  controle.escolher(DateTime(mes.year, mes.month + 1)),
              icon: const Icon(Icons.chevron_right),
            ),
            // Numa tela larga cabe na mesma linha; embaixo, abria um vão.
            if (!ehAtual && larga)
              IconButton(
                tooltip: 'Voltar para o mês atual',
                onPressed: () => controle.escolher(hoje),
                icon: const Icon(Icons.today),
              ),
          ],
        ),
        if (!ehAtual && !larga)
          TextButton(
            onPressed: () => controle.escolher(hoje),
            child: const Text('Voltar para o mês atual'),
          ),
      ],
    );
    if (!larga) return seletor;
    // Esticado, as setas iam parar cada uma numa ponta da tela.
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(width: ehAtual ? 320 : 368, child: seletor),
    );
  }
}

class _DialogoDeMes extends StatefulWidget {
  const _DialogoDeMes(this.atual);

  final DateTime atual;

  @override
  State<_DialogoDeMes> createState() => _DialogoDeMesState();
}

class _DialogoDeMesState extends State<_DialogoDeMes> {
  late int _ano = widget.atual.year;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          IconButton(
            tooltip: 'Ano anterior',
            onPressed: () => setState(() => _ano--),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(child: Text('$_ano', textAlign: TextAlign.center)),
          IconButton(
            tooltip: 'Próximo ano',
            onPressed: () => setState(() => _ano++),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: espacoEntreLinhas(context),
          children: [
            for (var mes = 1; mes <= 12; mes++)
              ChoiceChip(
                label: Text(nomeDoMes(DateTime(_ano, mes)).substring(0, 3)),
                selected:
                    _ano == widget.atual.year && mes == widget.atual.month,
                onSelected: (_) => Navigator.pop(context, DateTime(_ano, mes)),
              ),
          ],
        ),
      ),
    );
  }
}
