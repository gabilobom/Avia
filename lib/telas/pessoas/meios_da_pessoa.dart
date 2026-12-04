import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dominio/bancos.dart';
import '../ajustes/tela_cartao.dart';
import '../ajustes/tela_cartoes.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import 'formulario_conta_bancaria.dart';

class MeiosDaPessoa extends ConsumerWidget {
  const MeiosDaPessoa({super.key, this.pessoaId});

  final int? pessoaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final cartoes = (ref.watch(cartoesProvider).value ?? const [])
        .where((c) => c.pessoaId == pessoaId)
        .toList();
    final contas = (ref.watch(contasBancariasProvider).value ?? const [])
        .where((c) => c.pessoaId == pessoaId)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titulo(
          'Cartões de crédito',
          'Adicionar cartão',
          Icons.add_card,
          () => abrirTela(context, FormularioCartao(pessoaId: pessoaId)),
        ),
        if (cartoes.isEmpty) const _Nenhum('Nenhum cartão.'),
        for (final cartao in cartoes)
          ListTile(
            leading: Icon(Icons.credit_card, color: corDe(cartao.cor)),
            title: Text(cartao.nome),
            subtitle: Text(
              'Fecha dia ${cartao.fechamento}, vence dia ${cartao.vencimento}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => abrirTela(context, TelaCartao(cartao: cartao)),
          ),
        _Titulo(
          'Contas bancárias',
          'Adicionar conta',
          Icons.account_balance,
          () => abrirTela(context, FormularioContaBancaria(pessoaId: pessoaId)),
        ),
        if (contas.isEmpty) const _Nenhum('Nenhuma conta.'),
        for (final conta in contas)
          ListTile(
            leading: Icon(
              Icons.account_balance,
              color: corDe(conta.cor) ?? Color(tipoDeBanco(conta.banco).cor),
            ),
            title: Text(conta.nome),
            subtitle: Text(
              [
                nomeDoTipoDeConta(conta.tipo),
                if (conta.empresa) 'Empresa',
                tipoDeBanco(conta.banco).nome,
                if (conta.agencia case final agencia?) 'ag. $agencia',
                if (conta.numero case final numero?) 'conta $numero',
              ].join(' · '),
              style: tema.textTheme.bodySmall,
            ),
            trailing: const Icon(Icons.edit, size: 18),
            onTap: () =>
                abrirTela(context, FormularioContaBancaria(conta: conta)),
          ),
      ],
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.dica, this.icone, this.aoTocar);

  final String texto;
  final String dica;
  final IconData icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
    child: Row(
      children: [
        Expanded(
          child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
        ),
        IconButton(tooltip: dica, onPressed: aoTocar, icon: Icon(icone)),
      ],
    ),
  );
}

class _Nenhum extends StatelessWidget {
  const _Nenhum(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Text(texto),
  );
}

class TelaMeusMeios extends StatelessWidget {
  const TelaMeusMeios({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Meus cartões e contas')),
    body: const SafeArea(child: SingleChildScrollView(child: MeiosDaPessoa())),
  );
}

class SeletorDeDono extends ConsumerWidget {
  const SeletorDeDono({
    super.key,
    required this.pessoaId,
    required this.aoMudar,
  });

  final int? pessoaId;
  final ValueChanged<int?> aoMudar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = [
      for (final p in ref.watch(pessoasProvider).value ?? const [])
        if (!p.ehEu && (p.ativo || p.id == pessoaId)) p,
    ];
    return DropdownButtonFormField<int?>(
      key: ValueKey(pessoaId),
      initialValue: pessoaId,
      decoration: const InputDecoration(labelText: 'De quem é'),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('Eu')),
        for (final pessoa in pessoas)
          DropdownMenuItem<int?>(value: pessoa.id, child: Text(pessoa.nome)),
      ],
      onChanged: aoMudar,
    );
  }
}
