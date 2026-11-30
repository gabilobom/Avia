import 'package:material_ui/material_ui.dart';

import '../../dados/banco.dart';
import '../../dominio/rateio.dart';

class CampoCotas extends StatelessWidget {
  const CampoCotas({
    super.key,
    required this.pessoas,
    required this.cotas,
    required this.aoMudar,
  });

  final List<Pessoa> pessoas;
  final Map<int, int> cotas;
  final VoidCallback aoMudar;

  @override
  Widget build(BuildContext context) {
    final total = cotas.values.fold(0, (s, v) => s + v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final pessoa in pessoas) ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(pessoa.nome),
            value: cotas.containsKey(pessoa.id),
            onChanged: (marcada) {
              if (marcada ?? false) {
                cotas[pessoa.id] = 1;
              } else {
                cotas.remove(pessoa.id);
              }
              aoMudar();
            },
          ),
          if (cotas[pessoa.id] case final quantas?)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    quantas == 1
                        ? 'Paga por 1 pessoa'
                        : 'Paga por $quantas pessoas',
                  ),
                ),
                IconButton(
                  tooltip: 'Menos para ${pessoa.nome}',
                  onPressed: quantas > 1
                      ? () {
                          cotas[pessoa.id] = quantas - 1;
                          aoMudar();
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                IconButton(
                  tooltip: 'Mais para ${pessoa.nome}',
                  onPressed: quantas < maximoDeCotas
                      ? () {
                          cotas[pessoa.id] = quantas + 1;
                          aoMudar();
                        }
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
        ],
        Text('Total: $total pessoa(s) no rateio'),
      ],
    );
  }
}
