import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../ajustes/tela_cartoes.dart';
import '../boletos/formulario_boleto.dart';
import '../captura/tela_leitor.dart';
import '../cobrancas/formulario_compra.dart';
import '../cobrancas/formulario_fatura.dart';
import '../comum/componentes.dart';
import '../comum/larguras.dart';
import '../financas/formulario_entrada.dart';
import '../financas/reservas.dart';
import '../grupos/formulario_gasto.dart';
import '../grupos/formulario_grupo.dart';
import '../importar/tela_gmail.dart';
import '../../core/loja.dart';
import '../investimentos/formulario_investimento.dart';
import 'formulario_transferencia.dart';

void abrirNovaConta(BuildContext context) {
  if (telaLarga(context)) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
          child: _Adicionar(origem: context),
        ),
      ),
    );
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _Adicionar(origem: context),
  );
}

class _Adicionar extends ConsumerWidget {
  const _Adicionar({required this.origem});

  final BuildContext origem;

  Future<T?> _escolherDaLista<T>(String titulo, List<(String, T)> opcoes) =>
      showDialog<T>(
        context: origem,
        builder: (dialogo) => SimpleDialog(
          title: Text(titulo),
          children: [
            for (final (rotulo, valor) in opcoes)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogo, valor),
                child: Text(rotulo),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void fecharEAbrir(Widget tela) {
      Navigator.pop(context);
      abrirTela(origem, tela);
    }

    Future<void> lerCodigo() async {
      Navigator.pop(context);
      final lido = await Navigator.of(origem)
          .push<String>(MaterialPageRoute(builder: (_) => const TelaLeitor()));
      if (lido == null || !origem.mounted) return;
      abrirTela(origem, FormularioBoleto(inicial: BoletoInicial(codigo: lido)));
    }

    Future<void> gastoDeGrupo() async {
      Navigator.pop(context);
      final abertos = [
        for (final g in ref.read(gruposProvider).value ?? const [])
          if (g.grupo.encerradoEm == null) g,
      ];
      if (abertos.isEmpty) {
        abrirTela(origem, const FormularioGrupo());
        return;
      }
      final grupo = abertos.length == 1
          ? abertos.single
          : await _escolherDaLista('Qual grupo?', [
              for (final g in abertos) (g.grupo.nome, g),
            ]);
      if (grupo == null || !origem.mounted) return;
      abrirTela(origem, FormularioGasto(grupo: grupo));
    }

    Future<void> guardar() async {
      Navigator.pop(context);
      final reservas = ref.read(reservasProvider).value ?? const [];
      if (reservas.isEmpty) {
        abrirTela(origem, const FormularioReserva());
        return;
      }
      final id = reservas.length == 1
          ? reservas.single.reserva.id
          : await _escolherDaLista('Qual reserva?', [
              for (final r in reservas) (r.reserva.nome, r.reserva.id),
            ]);
      if (id == null || !origem.mounted) return;
      abrirTela(origem, TelaReserva(id: id));
    }

    // Só o ícone e um nome curto; a explicação aparece ao segurar o dedo.
    Widget opcao(
      IconData icone,
      String titulo,
      String detalhe,
      VoidCallback aoTocar,
    ) => Tooltip(
      message: detalhe,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(context)
                    .colorScheme
                    .onPrimaryContainer,
                child: Icon(icone, size: 26),
              ),
              Text(
                titulo,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                'Adicionar',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                // Cresce com a letra do celular: o nome ocupa até 2 linhas.
                mainAxisExtent: 80 + MediaQuery.textScalerOf(context).scale(40),
              ),
              children: [
                opcao(
                  Icons.receipt,
                  'Conta a pagar',
                  'Boleto, Pix ou conta que se repete',
                  () => fecharEAbrir(const FormularioBoleto()),
                ),
                opcao(
                  Icons.qr_code_scanner,
                  'Ler código',
                  'Abre a câmera e já preenche a conta',
                  lerCodigo,
                ),
                opcao(
                  Icons.shopping_bag,
                  'Compra no cartão',
                  'Sua, parcelada, assinatura ou dividida para cobrar',
                  () => fecharEAbrir(const FormularioCompra()),
                ),
                opcao(
                  Icons.request_quote,
                  'Fatura do mês',
                  'Só o total do cartão, sem lançar compra por compra',
                  () => fecharEAbrir(const FormularioFatura()),
                ),
                opcao(
                  Icons.savings,
                  'Entrada',
                  'Dinheiro que entra: salário, extra, reembolso',
                  () => fecharEAbrir(const FormularioEntrada()),
                ),
                opcao(
                  Icons.luggage,
                  'Gasto de grupo',
                  'Viagem ou rateio entre várias pessoas',
                  gastoDeGrupo,
                ),
                opcao(
                  Icons.account_balance,
                  'Reserva',
                  'Dinheiro guardado, com meta, sem rendimento',
                  guardar,
                ),
                if ((ref.watch(contasBancariasProvider).value ?? const [])
                        .where((c) => c.pessoaId == null)
                        .length >
                    1)
                  opcao(
                    Icons.swap_horiz,
                    'Transferência',
                    'Moveu dinheiro de uma conta sua para outra',
                    () => fecharEAbrir(const FormularioTransferencia()),
                  ),
                opcao(
                  Icons.trending_up,
                  'Investimento',
                  'CDB, Tesouro, cofrinho e outros: quanto rende e quando sai',
                  () => fecharEAbrir(const FormularioInvestimento()),
                ),
                opcao(
                  Icons.credit_card,
                  'Cartão',
                  'Cadastre o cartão e a fatura entra todo mês',
                  () => fecharEAbrir(const TelaCartoes()),
                ),
                if (!versaoDaLoja)
                  opcao(
                    Icons.mail,
                    'Buscar no Gmail',
                    'Boletos e Pix que chegaram por e-mail',
                    () => fecharEAbrir(const TelaGmail()),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
