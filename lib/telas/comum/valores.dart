import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/dinheiro.dart';

const _chave = 'valores_ocultos';

bool valoresOcultos = false;

String mostrarCentavos(int centavos) =>
    valoresOcultos ? 'R\$ ••••' : formatarCentavos(centavos);

Future<void> carregarVisibilidadeDosValores() async {
  final preferencias = await SharedPreferences.getInstance();
  valoresOcultos = preferencias.getBool(_chave) ?? false;
}

void _marcar(Element elemento) {
  elemento.markNeedsBuild();
  elemento.visitChildren(_marcar);
}

Future<void> alternarVisibilidadeDosValores() async {
  valoresOcultos = !valoresOcultos;
  WidgetsBinding.instance.rootElement?.visitChildren(_marcar);
  final preferencias = await SharedPreferences.getInstance();
  await preferencias.setBool(_chave, valoresOcultos);
}

class BotaoDeVisibilidade extends StatelessWidget {
  const BotaoDeVisibilidade({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: valoresOcultos ? 'Mostrar valores' : 'Ocultar valores',
    onPressed: alternarVisibilidadeDosValores,
    icon: Icon(valoresOcultos ? Icons.visibility_off : Icons.visibility),
  );
}
