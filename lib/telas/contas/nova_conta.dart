import 'package:material_ui/material_ui.dart';

import '../ajustes/tela_cartoes.dart';
import '../boletos/formulario_boleto.dart';
import '../cobrancas/formulario_compra.dart';
import '../comum/componentes.dart';
import '../grupos/tela_grupos.dart';
import '../importar/tela_gmail.dart';

void abrirNovaConta(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (folha) {
      void escolher(Widget formulario) {
        Navigator.pop(folha);
        abrirTela(context, formulario);
      }

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.receipt),
                title: const Text('Boleto'),
                subtitle: const Text('Uma conta para pagar ou repassar'),
                onTap: () => escolher(const FormularioBoleto()),
              ),
              ListTile(
                leading: const Icon(Icons.groups),
                title: const Text('Cobrança'),
                subtitle: const Text(
                  'Compra no meu cartão: à vista, parcelada ou dividida',
                ),
                onTap: () => escolher(const FormularioCompra()),
              ),
              ListTile(
                leading: const Icon(Icons.credit_card),
                title: const Text('Cartão de crédito'),
                subtitle: const Text(
                  'Cadastre o cartão e a fatura entra em Contas todo mês',
                ),
                onTap: () => escolher(const TelaCartoes()),
              ),
              ListTile(
                leading: const Icon(Icons.luggage),
                title: const Text('Grupos e viagens'),
                subtitle: const Text('Dividir gastos entre várias pessoas'),
                onTap: () => escolher(const TelaGrupos()),
              ),
              ListTile(
                leading: const Icon(Icons.mail),
                title: const Text('Buscar no Gmail'),
                subtitle: const Text('Encontrar boletos que chegaram em PDF'),
                onTap: () => escolher(const TelaGmail()),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

class BotaoNovaConta extends StatelessWidget {
  const BotaoNovaConta({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    onPressed: () => abrirNovaConta(context),
    icon: const Icon(Icons.add),
    label: const Text('Nova conta'),
  );
}
