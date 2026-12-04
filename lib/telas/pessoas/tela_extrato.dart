import '../comum/valores.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../boletos/envio_boleto.dart';
import '../boletos/item_boleto.dart';
import '../cobrancas/envio_cobranca.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import 'formulario_pessoa.dart';
import 'meios_da_pessoa.dart';

class TelaExtrato extends ConsumerWidget {
  const TelaExtrato({super.key, required this.pessoa});

  final Pessoa pessoa;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final atual =
        ref
            .watch(pessoasProvider)
            .value
            ?.where((p) => p.id == pessoa.id)
            .firstOrNull ??
        pessoa;
    final boletos = (ref.watch(boletosProvider).value ?? const [])
        .where((b) => b.boleto.responsavelId == pessoa.id)
        .toList();
    final cobrancas = (ref.watch(cobrancasProvider).value ?? const [])
        .where((c) => c.pessoa.id == pessoa.id)
        .toList();
    final devendo = cobrancas.fold(0, (soma, c) => soma + c.saldo);
    final recebido = cobrancas.fold(0, (soma, c) => soma + c.recebido);
    final boletosEmAberto = [
      for (final b in boletos)
        if (b.boleto.pagoEm == null) b,
    ];
    final comEla = boletosEmAberto.fold(
      0,
      (soma, b) => soma + (b.boleto.valorCentavos ?? 0),
    );
    final itens = [
      for (final b in boletosEmAberto) ItemBoleto(b),
      for (final c in cobrancas)
        if (c.saldo > 0) ItemCobranca(c),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(atual.nome),
        actions: [
          IconButton(
            tooltip: 'Editar pessoa',
            onPressed: () =>
                abrirTela(context, FormularioPessoa(pessoa: atual)),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            if (atual.chavePix case final chave?)
              Card(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: ListTile(
                  leading: const Icon(Icons.pix),
                  title: Text('Pix de ${atual.nome}'),
                  subtitle: Text(chave),
                  trailing: IconButton(
                    tooltip: 'Copiar Pix',
                    icon: const Icon(Icons.copy),
                    onPressed: () async {
                      final mensageiro = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: chave));
                      mensageiro.showSnackBar(
                        const SnackBar(
                          content: Text('Pix copiado. Cole no app do banco.'),
                        ),
                      );
                    },
                  ),
                ),
              ),
            Card(
              margin: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final (nome, valor) in [
                    ('Me deve', devendo),
                    ('Já me pagou', recebido),
                    ('Boletos com essa pessoa', comEla),
                  ])
                    ListTile(
                      title: Text(nome),
                      trailing: Text(
                        mostrarCentavos(valor),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                ],
              ),
            ),
            MeiosDaPessoa(pessoaId: pessoa.id),
            if (devendo > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FilledButton.icon(
                  onPressed: () => abrirCobrancaDaPessoa(context, atual),
                  icon: const Icon(Icons.send),
                  label: const Text('Cobrar no WhatsApp'),
                ),
              ),
            if (boletosEmAberto.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: OutlinedButton.icon(
                  onPressed: () => abrirEnvioDeBoletosEmLote(
                    context,
                    pessoa: atual,
                    boletos: boletosEmAberto,
                  ),
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('Enviar contas para pagar'),
                ),
              ),
            if (itens.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Nada em aberto.', textAlign: TextAlign.center),
              ),
            ...itens,
          ],
        ),
      ),
    );
  }
}
