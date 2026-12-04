import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../dados/banco.dart';
import '../../dominio/bancos.dart';
import '../../dominio/modelos.dart';
import '../ajustes/tela_cartao.dart';
import '../ajustes/tela_cartoes.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../pessoas/formulario_conta_bancaria.dart';

class PessoaDoInicio extends Notifier<int?> {
  @override
  int? build() => null;

  void escolher(int? id) => state = id;
}

final pessoaDoInicioProvider = NotifierProvider<PessoaDoInicio, int?>(
  PessoaDoInicio.new,
);

int? _idDoEu(List<Pessoa> pessoas) =>
    pessoas.where((p) => p.ehEu).firstOrNull?.id;

bool _ehDe(int? dono, int pessoaId, int? eu) => (dono ?? eu) == pessoaId;

List<BoletoDetalhado> boletosDaPessoa(
  List<BoletoDetalhado> boletos,
  List<CartaoDeCredito> cartoes,
  List<Pessoa> pessoas,
  int? pessoaId,
) {
  if (pessoaId == null) return boletos;
  final eu = _idDoEu(pessoas);
  return [
    for (final item in boletos)
      if (_ehDe(
        item.boleto.cartaoId != null
            ? cartoes
                  .where((c) => c.id == item.boleto.cartaoId)
                  .firstOrNull
                  ?.pessoaId
            : item.boleto.responsavelId,
        pessoaId,
        eu,
      ))
        item,
  ];
}

List<CobrancaDetalhada> cobrancasDaPessoa(
  List<CobrancaDetalhada> cobrancas,
  int? pessoaId,
) => pessoaId == null
    ? cobrancas
    : [
        for (final item in cobrancas)
          if (item.pessoa.id == pessoaId) item,
      ];

class FiltroDePessoasDoInicio extends ConsumerWidget {
  const FiltroDePessoasDoInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = (ref.watch(pessoasProvider).value ?? const <Pessoa>[])
        .where((p) => p.ativo)
        .toList();
    if (pessoas.length < 2) return const SizedBox.shrink();
    final escolhida = ref.watch(pessoaDoInicioProvider);
    final notificador = ref.read(pessoaDoInicioProvider.notifier);
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Todos'),
              selected: escolhida == null,
              onSelected: (_) => notificador.escolher(null),
            ),
          ),
          for (final pessoa in pessoas)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(pessoa.ehEu ? 'Eu' : pessoa.nome),
                selected: escolhida == pessoa.id,
                onSelected: (_) => notificador.escolher(pessoa.id),
              ),
            ),
        ],
      ),
    );
  }
}

class MeiosDoInicio extends ConsumerWidget {
  const MeiosDoInicio({super.key, required this.mes});

  final DateTime mes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = ref.watch(pessoasProvider).value ?? const <Pessoa>[];
    final escolhida = ref.watch(pessoaDoInicioProvider);
    final eu = _idDoEu(pessoas);
    final cartoes = [
      for (final c
          in ref.watch(cartoesProvider).value ?? const <CartaoDeCredito>[])
        if (escolhida == null || _ehDe(c.pessoaId, escolhida, eu)) c,
    ];
    final contas = [
      for (final c
          in ref.watch(contasBancariasProvider).value ??
              const <ContaBancaria>[])
        if (escolhida == null || _ehDe(c.pessoaId, escolhida, eu)) c,
    ];
    final boletos =
        ref.watch(boletosProvider).value ?? const <BoletoDetalhado>[];
    final competencia = competenciaDe(mes);
    String dono(int? id) =>
        pessoas.where((p) => p.id == (id ?? eu)).firstOrNull?.nome ?? '';
    final donoNovo = escolhida == eu ? null : escolhida;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Cabecalho(
          'Cartões',
          'Novo cartão',
          () => abrirTela(context, FormularioCartao(pessoaId: donoNovo)),
        ),
        if (cartoes.isEmpty)
          const _Nenhum('Nenhum cartão ainda.')
        else
          _Faixa([
            for (final cartao in cartoes)
              _CartaoNaFaixa(
                cartao: cartao,
                dono: dono(cartao.pessoaId),
                fatura: boletos
                    .where(
                      (b) =>
                          b.boleto.cartaoId == cartao.id &&
                          b.boleto.competencia == competencia,
                    )
                    .firstOrNull
                    ?.boleto,
              ),
          ]),
        _Cabecalho(
          'Contas bancárias',
          'Nova conta',
          () => abrirTela(context, FormularioContaBancaria(pessoaId: donoNovo)),
        ),
        if (contas.isEmpty)
          const _Nenhum('Nenhuma conta bancária ainda.')
        else
          _Faixa([
            for (final conta in contas)
              _ContaNaFaixa(conta: conta, dono: dono(conta.pessoaId)),
          ]),
      ],
    );
  }
}

class _Nenhum extends StatelessWidget {
  const _Nenhum(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Text(texto, style: Theme.of(context).textTheme.bodySmall),
  );
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho(this.texto, this.rotuloDoAdicionar, this.aoAdicionar);

  final String texto;
  final String rotuloDoAdicionar;
  final VoidCallback aoAdicionar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
    child: Row(
      children: [
        Expanded(
          child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
        ),
        TextButton.icon(
          onPressed: aoAdicionar,
          icon: const Icon(Icons.add, size: 18),
          label: Text(rotuloDoAdicionar),
        ),
      ],
    ),
  );
}

class _Faixa extends StatefulWidget {
  const _Faixa(this.itens);

  final List<Widget> itens;

  @override
  State<_Faixa> createState() => _FaixaState();
}

class _FaixaState extends State<_Faixa> {
  final _controle = PageController();
  int _pagina = 0;

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          height: 176,
          child: PageView(
            controller: _controle,
            onPageChanged: (i) => setState(() => _pagina = i),
            children: [
              for (final item in widget.itens)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: item,
                ),
            ],
          ),
        ),
        if (widget.itens.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.itens.length; i++)
                  Container(
                    width: i == _pagina ? 18 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _pagina ? cor.primary : cor.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Fundo extends StatelessWidget {
  const _Fundo({required this.cor, required this.onTap, required this.filho});

  final Color cor;
  final VoidCallback onTap;
  final Widget filho;

  @override
  Widget build(BuildContext context) {
    final claro = cor.computeLuminance() > 0.55;
    final texto = claro ? Colors.black87 : Colors.white;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: cor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: texto),
              child: IconTheme(
                data: IconThemeData(color: texto),
                child: filho,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartaoNaFaixa extends StatelessWidget {
  const _CartaoNaFaixa({
    required this.cartao,
    required this.dono,
    required this.fatura,
  });

  final CartaoDeCredito cartao;
  final String dono;
  final Boleto? fatura;

  @override
  Widget build(BuildContext context) {
    final valor = fatura?.valorCentavos;
    final paga = fatura?.pagoEm != null;
    return _Fundo(
      cor: corDe(cartao.cor) ?? const Color(0xFF3B4A6B),
      onTap: () => abrirTela(context, TelaCartao(cartao: cartao)),
      filho: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.credit_card, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cartao.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          if (dono.isNotEmpty) Text(dono, maxLines: 1),
          const Spacer(),
          Text(
            valor == null ? 'Sem fatura' : mostrarCentavos(valor),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          Text(
            'Fecha dia ${cartao.fechamento} · melhor dia de compra: '
            'dia ${melhorDiaDeCompra(cartao.fechamento)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            fatura == null
                ? 'Vence dia ${cartao.vencimento}'
                : '${paga ? 'Paga' : 'Vence'} ${formatarData(paga ? fatura!.pagoEm! : fatura!.vencimento)}',
          ),
        ],
      ),
    );
  }
}

class _ContaNaFaixa extends StatelessWidget {
  const _ContaNaFaixa({required this.conta, required this.dono});

  final ContaBancaria conta;
  final String dono;

  @override
  Widget build(BuildContext context) {
    final banco = tipoDeBanco(conta.banco);
    return _Fundo(
      cor: corDe(conta.cor) ?? Color(banco.cor),
      onTap: () => abrirTela(context, FormularioContaBancaria(conta: conta)),
      filho: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  conta.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          if (dono.isNotEmpty) Text(dono, maxLines: 1),
          const Spacer(),
          Text(
            '${nomeDoTipoDeConta(conta.tipo)}'
            '${conta.empresa ? ' · Empresa' : ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(banco.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (conta.documento case final cnpj?)
            Text('CNPJ $cnpj', maxLines: 1, overflow: TextOverflow.ellipsis),
          if (conta.agencia != null || conta.numero != null)
            Text(
              [
                if (conta.agencia case final a?) 'ag. $a',
                if (conta.numero case final n?) 'cc $n',
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
