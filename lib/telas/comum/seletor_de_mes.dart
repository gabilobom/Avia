import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/mes.dart';
import '../../dominio/mensagens.dart';

class SeletorDeMes extends ConsumerWidget {
  const SeletorDeMes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesProvider);
    final controle = ref.read(mesEscolhidoProvider.notifier);
    void passar(int passo) =>
        controle.escolher(DateTime(mes.year, mes.month + passo));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Mês anterior',
            onPressed: () => passar(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: () async {
                final escolha = await showDialog<DateTime>(
                  context: context,
                  builder: (_) => _EscolhaDeMes(mes),
                );
                if (escolha != null) controle.escolher(escolha);
              },
              icon: const Icon(Icons.calendar_month),
              label: Text(
                '${nomeDoMes(mes)} de ${mes.year}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Próximo mês',
            onPressed: () => passar(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _EscolhaDeMes extends StatefulWidget {
  const _EscolhaDeMes(this.inicial);

  final DateTime inicial;

  @override
  State<_EscolhaDeMes> createState() => _EscolhaDeMesState();
}

class _EscolhaDeMesState extends State<_EscolhaDeMes> {
  late int _ano = widget.inicial.year;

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
          runSpacing: 4,
          children: [
            for (var m = 1; m <= 12; m++)
              ChoiceChip(
                label: Text(nomeDoMes(DateTime(_ano, m)).substring(0, 3)),
                selected:
                    _ano == widget.inicial.year && m == widget.inicial.month,
                onSelected: (_) =>
                    Navigator.pop(context, DateTime(_ano, m)),
              ),
          ],
        ),
      ),
    );
  }
}
