import 'package:material_ui/material_ui.dart';

const maximoDeCotas = 50;

class ContadorDeCotas extends StatelessWidget {
  const ContadorDeCotas({
    super.key,
    required this.nome,
    required this.cotas,
    required this.aoMudar,
    this.detalhe,
  });

  final String nome;
  final int cotas;
  final ValueChanged<int> aoMudar;
  final String? detalhe;

  @override
  Widget build(BuildContext context) {
    final texto = cotas == 1 ? 'paga por 1 pessoa' : 'paga por $cotas pessoas';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nome, style: Theme.of(context).textTheme.titleMedium),
              Text(detalhe == null ? texto : '$texto · $detalhe'),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Diminuir cotas de $nome',
          onPressed: cotas > 1 ? () => aoMudar(cotas - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('$cotas', style: Theme.of(context).textTheme.titleLarge),
        IconButton(
          tooltip: 'Aumentar cotas de $nome',
          onPressed: cotas < maximoDeCotas ? () => aoMudar(cotas + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
