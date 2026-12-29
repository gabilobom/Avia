import '../comum/valores.dart';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/indices.dart';
import '../../app/provedores.dart';
import '../../app/tema.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dominio/bancos.dart';
import '../../dominio/contas.dart';
import '../../dominio/faturas.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../ajustes/tela_cartao.dart';
import '../ajustes/tela_cartoes.dart';
import '../cartoes/gastos_nos_cartoes.dart';
import '../cartoes/tela_faturas.dart';
import '../comum/campo_de_valor.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../comum/larguras.dart';
import '../financas/reservas.dart';
import '../investimentos/formulario_investimento.dart';
import '../investimentos/grafico_de_evolucao.dart';
import '../investimentos/tela_investimento.dart';
import '../investimentos/tela_investimentos.dart';
import '../pessoas/formulario_conta_bancaria.dart';
import '../../dominio/investimentos.dart';

class PessoaDoInicio extends Notifier<int?> {
  /// O que ela escolheu à mão. Guardado aqui porque a lista de pessoas
  /// mudar não pode jogar o filtro de volta para mim.
  bool _escolheu = false;
  int? _escolha;

  /// O Início abre no que é meu: é o recorte do dia a dia, e "Todos" fica
  /// a um toque, no primeiro chip.
  @override
  int? build() {
    final pessoas = ref.watch(pessoasProvider).value;
    if (_escolheu) return _escolha;
    return _idDoEu(pessoas ?? const []);
  }

  void escolher(int? id) {
    _escolheu = true;
    _escolha = id;
    state = id;
  }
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
    final opcoes = [
      ChoiceChip(
        label: const Text('Todos'),
        selected: escolhida == null,
        onSelected: (_) => notificador.escolher(null),
      ),
      for (final pessoa in pessoas)
        ChoiceChip(
          label: Text(pessoa.ehEu ? 'Eu' : pessoa.nome),
          selected: escolhida == pessoa.id,
          onSelected: (_) => notificador.escolher(pessoa.id),
        ),
    ];
    // No tablet em pé quebrar em três linhas empurrava o mês para baixo: lá é
    // uma linha que desliza, como no celular.
    if (telaLarga(context) &&
        MediaQuery.sizeOf(context).width >= larguraDeNotebook) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: Wrap(
          spacing: 8,
          runSpacing: espacoEntreLinhas(context),
          children: opcoes,
        ),
      );
    }
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          for (final opcao in opcoes)
            Padding(padding: const EdgeInsets.only(right: 8), child: opcao),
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
    final entradas = ref.watch(entradasProvider).value ?? const <Entrada>[];
    final parcelas =
        ref.watch(parcelasProvider).value ?? const <ParcelaDaCompra>[];
    final recebimentos =
        ref.watch(recebimentosProvider).value ?? const <Recebimento>[];
    final transferencias =
        ref.watch(transferenciasProvider).value ??
        const <TransferenciaDeConta>[];
    final guardado =
        ref.watch(movimentosDeReservaProvider).value ??
        const <MovimentoDeReserva>[];
    final movimentosDeInvestimento =
        ref.watch(movimentosDeInvestimentoProvider).value ??
        const <MovimentoDeInvestimento>[];
    final posicoes = [
      for (final p in ref.watch(posicoesProvider))
        if (escolhida == null || _ehDe(p.investimento.pessoaId, escolhida, eu))
          p,
    ];
    // Reserva não tem dono: é sempre minha.
    final reservas = escolhida == null || escolhida == eu
        ? ref.watch(reservasProvider).value ?? const <ReservaComSaldo>[]
        : const <ReservaComSaldo>[];
    final competencia = competenciaDe(mes);
    final valores = valoresDasFaturas(parcelas: parcelas, boletos: boletos);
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
        else ...[
          _ResumoDosCartoes(
            total: [for (final c in cartoes) valores[(c.id, competencia)] ?? 0]
                .fold(0, (soma, valor) => soma + valor),
            mes: mes,
            pessoaId: escolhida,
            eu: eu,
            podeLancar: cartoes.any((c) => c.pessoaId == null),
          ),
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
        ],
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
              _ContaNaFaixa(
                conta: conta,
                dono: dono(conta.pessoaId),
                saldo: conta.pessoaId == null
                    ? saldoDaConta(
                        conta: conta,
                        entradas: entradas,
                        boletos: boletos,
                        parcelas: parcelas,
                        recebimentos: recebimentos,
                        transferencias: transferencias,
                        reservas: guardado,
                        investimentos: movimentosDeInvestimento,
                      )
                    : null,
              ),
          ]),
        _Cabecalho(
          'Investimentos e cofrinhos',
          'Novo',
          () => abrirTela(context, FormularioInvestimento(pessoaId: donoNovo)),
        ),
        if (posicoes.isEmpty && reservas.isEmpty)
          const _Nenhum('Nenhum investimento ou cofrinho ainda.')
        else ...[
          if (posicoes.isNotEmpty)
            _ResumoDosInvestimentos(posicoes, pessoaId: escolhida, eu: eu),
          _Faixa([
            for (final posicao in posicoes)
              _InvestimentoNaFaixa(
                posicao: posicao,
                dono: dono(posicao.investimento.pessoaId),
              ),
            for (final reserva in reservas) _ReservaNaFaixa(reserva),
          ]),
        ],
      ],
    );
  }
}

class _ResumoDosCartoes extends StatelessWidget {
  const _ResumoDosCartoes({
    required this.total,
    required this.mes,
    required this.pessoaId,
    required this.eu,
    required this.podeLancar,
  });

  final int total;
  final DateTime mes;
  final int? pessoaId;
  final int? eu;

  /// Só cartão meu tem fatura para lançar.
  final bool podeLancar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          'Faturas de ${nomeDoMes(mes)}: ${mostrarCentavos(total)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Wrap(
          spacing: 8,
          runSpacing: espacoEntreLinhas(context),
          children: [
            ActionChip(
              avatar: const Icon(Icons.view_list, size: 18),
              label: const Text('Ver cartões'),
              onPressed: () =>
                  abrirTela(context, TelaFaturas(pessoaId: pessoaId, eu: eu)),
            ),
            if (podeLancar)
              ActionChip(
                avatar: const Icon(Icons.edit, size: 18),
                label: const Text('Lançar faturas'),
                onPressed: () => abrirTela(
                  context,
                  TelaFaturas(pessoaId: pessoaId, eu: eu, lancando: true),
                ),
              ),
            ActionChip(
              avatar: const Icon(Icons.bar_chart, size: 18),
              label: const Text('Gastos por mês'),
              onPressed: () => abrirTela(
                context,
                TelaGastosNosCartoes(pessoaId: pessoaId, eu: eu),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ResumoDosInvestimentos extends StatelessWidget {
  const _ResumoDosInvestimentos(
    this.posicoes, {
    required this.pessoaId,
    required this.eu,
  });

  final List<PosicaoDoInvestimento> posicoes;
  final int? pessoaId;
  final int? eu;

  @override
  Widget build(BuildContext context) {
    final aplicado = posicoes.fold(0, (soma, p) => soma + p.aplicado);
    final atual = posicoes.fold(0, (soma, p) => soma + p.atual);
    final ganho = posicoes.fold(0, (soma, p) => soma + p.ganho);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            'Aplicado ${mostrarCentavos(aplicado)} · vale '
            '${mostrarCentavos(atual)} · '
            '${ganho >= 0 ? 'rendeu' : 'perdeu'} '
            '${mostrarCentavos(ganho.abs())}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Wrap(
            spacing: 8,
            runSpacing: espacoEntreLinhas(context),
            children: [
              ActionChip(
                avatar: const Icon(Icons.view_list, size: 18),
                label: const Text('Ver todos'),
                onPressed: () => abrirTela(
                  context,
                  TelaInvestimentos(pessoaId: pessoaId, eu: eu),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.edit, size: 18),
                label: const Text('Atualizar valores'),
                onPressed: () => abrirTela(
                  context,
                  TelaInvestimentos(
                    pessoaId: pessoaId,
                    eu: eu,
                    ajustando: true,
                  ),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.bar_chart, size: 18),
                label: const Text('Evolução'),
                onPressed: () => abrirTela(
                  context,
                  TelaEvolucao(pessoaId: pessoaId, eu: eu),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InvestimentoNaFaixa extends StatelessWidget {
  const _InvestimentoNaFaixa({required this.posicao, required this.dono});

  final PosicaoDoInvestimento posicao;
  final String dono;

  @override
  Widget build(BuildContext context) {
    final investimento = posicao.investimento;
    final vence = posicao.diasParaVencer;
    final prazo = switch (posicao.resgate) {
      _ when posicao.encerrado => 'Resgatado',
      Resgate.diario => 'Liquidez diária',
      Resgate.vencido => 'Venceu: pode resgatar',
      Resgate.naCarencia =>
        'Libera ${prazoPorExtenso(investimento.carenciaAte!.difference(posicao.hoje).inDays)}',
      Resgate.liberado =>
        vence == null ? 'Sem vencimento' : 'Vence ${prazoPorExtenso(vence)}',
    };
    final rentabilidade = posicao.rentabilidade;
    return _Fundo(
      cor: corDoInvestimento(investimento),
      onTap: () => abrirTela(context, TelaInvestimento(id: investimento.id)),
      filho: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(iconeDoInvestimento(investimento.tipo), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  investimento.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          Text(
            [
              investimento.tipo.rotulo,
              rotuloDaTaxa(investimento),
              if (dono.isNotEmpty) dono,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          _ValorGrande(mostrarCentavos(posicao.atual)),
          if (posicao.temRendimento && rentabilidade != null)
            Text(
              // Curto, para a porcentagem caber no cartão estreito.
              '${posicao.ganho > 0 ? '+' : ''}'
              '${mostrarCentavos(posicao.ganho)} '
              '(${porcentagem(rentabilidade)})'
              '${posicao.estimado ? ' · estimado' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Text(prazo, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

/// A reserva de Finanças, guardada junto dos investimentos. Não rende no app:
/// só mostra o saldo e quanto falta para a meta.
class _ReservaNaFaixa extends StatelessWidget {
  const _ReservaNaFaixa(this.item);

  final ReservaComSaldo item;

  @override
  Widget build(BuildContext context) {
    final meta = item.reserva.meta;
    return _Fundo(
      cor: const Color(0xFF1F6F5C),
      onTap: () => abrirTela(context, TelaReserva(id: item.reserva.id)),
      filho: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.reserva.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const Text('Reserva'),
          const Spacer(),
          _ValorGrande(mostrarCentavos(item.saldo)),
          if (meta != null && meta > 0) ...[
            Text(
              'Meta de ${mostrarCentavos(meta)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (item.saldo / meta).clamp(0, 1),
              minHeight: 6,
              color: Colors.white,
              backgroundColor: Colors.white24,
              borderRadius: BorderRadius.circular(raioBarra),
            ),
          ],
        ],
      ),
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

/// Os cartões em grade, em quantas colunas couberem: no celular são duas, para
/// ver tudo sem passar de um em um.
class _Faixa extends StatelessWidget {
  const _Faixa(this.itens);

  final List<Widget> itens;

  @override
  Widget build(BuildContext context) {
    // Cresce com o tamanho da letra escolhido no aparelho.
    final escala = MediaQuery.textScalerOf(context);
    final altura = 28 + escala.scale(120);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: EmColunas(
        minimo: telaLarga(context) ? 200 : escala.scale(150),
        espacoVertical: 12,
        filhos: [
          for (final item in itens) SizedBox(height: altura, child: item),
        ],
      ),
    );
  }
}

/// O número em destaque do cartão, sempre numa linha só: encolhe em vez de
/// quebrar quando o cartão é estreito.
class _ValorGrande extends StatelessWidget {
  const _ValorGrande(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      texto,
      maxLines: 1,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
    ),
  );
}

class _Fundo extends StatelessWidget {
  const _Fundo({required this.cor, required this.onTap, required this.filho});

  final Color cor;
  final VoidCallback onTap;
  final Widget filho;

  @override
  Widget build(BuildContext context) {
    final texto = corDoTextoSobre(cor);
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: cor,
        borderRadius: BorderRadius.circular(raioCartao),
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
      cor: corDoCartao(cartao),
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
          _ValorGrande(valor == null ? 'Sem fatura' : mostrarCentavos(valor)),
          LayoutBuilder(
            builder: (context, limites) {
              final melhor = melhorDiaDeCompra(cartao.fechamento);
              final cabe =
                  limites.maxWidth >=
                  MediaQuery.textScalerOf(context).scale(290);
              return Text(
                cabe
                    ? 'Fecha dia ${cartao.fechamento} · melhor dia de compra: '
                          'dia $melhor'
                    : 'Melhor compra: dia $melhor',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            },
          ),
          Text(
            fatura == null
                ? 'Vence dia ${cartao.vencimento}'
                : '${paga ? 'Paga' : 'Vence'} ${formatarData(paga ? fatura!.pagoEm! : fatura!.vencimento)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Pergunta o saldo que o banco mostra e acerta o ponto de partida da conta
/// para o app mostrar o mesmo número.
Future<void> _ajustarSaldo(
  BuildContext context,
  WidgetRef ref,
  SaldoDaConta saldo,
) async {
  final repositorio = ref.read(repositorioProvider);
  var texto = '';
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('Ajustar saldo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            saldo.informado
                ? 'O app calcula ${mostrarCentavos(saldo.saldo)}. Quanto o '
                      'banco mostra hoje?'
                : 'Quanto o banco mostra hoje?',
          ),
          TextField(
            autofocus: true,
            keyboardType: tecladoDeValorComSinal,
            inputFormatters: formatoDeValorComSinal,
            decoration: const InputDecoration(prefixText: 'R\$ '),
            onChanged: (valor) => texto = valor,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: const Text('Ajustar'),
        ),
      ],
    ),
  );
  if (confirmado != true) return;
  final informado = lerCentavosComSinal(texto);
  if (informado == null) return;
  await repositorio.salvarContaBancaria(
    ContasBancariasCompanion(
      saldoInicial: Value(saldoInicialParaAjuste(saldo, informado)),
    ),
    id: saldo.conta.id,
  );
}

class _ContaNaFaixa extends ConsumerWidget {
  const _ContaNaFaixa({
    required this.conta,
    required this.dono,
    required this.saldo,
  });

  final ContaBancaria conta;
  final String dono;
  final SaldoDaConta? saldo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              // Só conta minha tem saldo calculado, então só ela se ajusta.
              if (saldo case final atual?)
                IconButton(
                  tooltip: 'Ajustar saldo',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  iconSize: 18,
                  onPressed: () => _ajustarSaldo(context, ref, atual),
                  icon: const Icon(Icons.tune),
                ),
            ],
          ),
          if (dono.isNotEmpty) Text(dono, maxLines: 1),
          const Spacer(),
          if (saldo?.informado ?? false)
            _ValorGrande(mostrarCentavos(saldo!.saldo)),
          Text(
            [
              nomeDoTipoDeConta(conta.tipo),
              if (conta.empresa) 'Empresa',
              banco.nome,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            [
              if (conta.agencia case final a?) 'ag. $a',
              if (conta.numero case final n?) 'cc $n',
              if (conta.documento case final cnpj?) 'CNPJ $cnpj',
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
