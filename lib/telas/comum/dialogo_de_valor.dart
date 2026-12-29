import 'package:material_ui/material_ui.dart';

import '../../core/dinheiro.dart';
import 'campo_conta.dart';
import 'campo_de_valor.dart';
import 'componentes.dart';

class ValorEConta {
  const ValorEConta({
    required this.valor,
    required this.contaId,
    this.marcado = false,
    this.data,
  });

  /// O dia do movimento, quando o diálogo pergunta por ele.
  final DateTime? data;

  final int? valor;
  final int? contaId;

  /// Se a opção extra do diálogo foi marcada.
  final bool marcado;
}

/// Pergunta um valor e em qual conta ele entra ou sai. É o mesmo diálogo do
/// recebimento de uma parte e do movimento de reserva: sem a conta, o dinheiro
/// se move no app sem se mover em conta nenhuma.
Future<ValorEConta?> pedirValorEConta(
  BuildContext context, {
  required String titulo,
  required String rotuloDaConta,
  int? contaInicial,
  String botao = 'Registrar',
  bool comConta = true,
  int? valorInicial,
  String? opcao,
  DateTime? dataInicial,
  String? ajudaDaData,
}) async {
  // O controlador fica fora do `builder`: se nascesse dentro, cada troca de
  // conta recriaria o campo e apagaria o que a pessoa já digitou.
  final campo = TextEditingController(
    text: valorInicial == null ? '' : centavosParaCampo(valorInicial),
  );
  var contaId = contaInicial;
  var marcado = false;
  var data = dataInicial;
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (dialogo) => StatefulBuilder(
      builder: (contexto, mudar) => AlertDialog(
        title: Text(titulo),
        // Rola: com o teclado aberto num aparelho pequeno o campo e a conta
        // não cabem no diálogo.
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              TextField(
                controller: campo,
                autofocus: true,
                keyboardType: tecladoDeValor,
                inputFormatters: formatoDeValor,
                decoration: const InputDecoration(prefixText: 'R\$ '),
              ),
              if (data != null)
                CampoData(
                  rotulo: 'Quando',
                  data: data,
                  aoMudar: (dia) => mudar(() => data = dia),
                ),
              if (ajudaDaData != null)
                Text(
                  ajudaDaData,
                  style: Theme.of(contexto).textTheme.bodySmall,
                ),
              if (comConta)
                CampoConta(
                  id: contaId,
                  rotulo: rotuloDaConta,
                  aoMudar: (id) => mudar(() => contaId = id),
                ),
              if (opcao != null)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(opcao),
                  value: marcado,
                  onChanged: (valor) => mudar(() => marcado = valor ?? false),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: Text(botao),
          ),
        ],
      ),
    ),
  );
  // Sem `dispose`: o diálogo ainda está animando a saída e usaria o
  // controlador depois de descartado.
  final texto = campo.text;
  if (confirmado != true) return null;
  return ValorEConta(
    valor: lerCentavos(texto),
    contaId: contaId,
    marcado: marcado,
    data: data,
  );
}
