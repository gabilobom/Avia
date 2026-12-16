import 'dart:math' as math;

import '../core/datas.dart';
import '../dados/banco.dart';
import 'indices.dart';

/// Alíquota do IR sobre o ganho de renda fixa tributada, pela tabela
/// regressiva: quanto mais tempo parado, menos imposto.
double aliquotaDeIr(int diasAplicado) {
  if (diasAplicado <= 180) return 0.225;
  if (diasAplicado <= 360) return 0.20;
  if (diasAplicado <= 720) return 0.175;
  return 0.15;
}

/// Quando dá para resgatar, visto de [hoje].
enum Resgate { diario, naCarencia, liberado, vencido }

typedef _Valor = ({int valor, bool estimado});
typedef _Informado = ({DateTime dia, int valor});

/// Quanto o investimento vale em [dia]. Parte do último valor [informado] (ou
/// do zero) e soma o que entrou e saiu depois dele, rendendo pela taxa
/// contratada quando há índice para isso. Sem índice, nada rende: não inventa.
_Valor _valorEm(
  Investimento investimento,
  Iterable<MovimentoDeInvestimento> movimentos,
  _Informado? informado,
  Indices indices,
  DateTime dia,
) {
  var total = 0.0;
  var estimado = false;
  void somar(int valor, DateTime desde) {
    final fator = fatorDeRendimento(investimento, indices, desde, dia);
    if (fator != null && fator != 1 && valor != 0) estimado = true;
    total += valor * (fator ?? 1);
  }

  if (informado != null) somar(informado.valor, informado.dia);
  for (final m in movimentos) {
    if (m.data.isAfter(dia)) continue;
    if (informado != null && !m.data.isAfter(informado.dia)) continue;
    somar(m.valor, m.data);
  }
  return (valor: math.max(0, total.round()), estimado: estimado);
}

/// Um investimento com tudo que se calcula a partir dos movimentos, do valor
/// que a pessoa informou e dos índices. Tudo em centavos.
class PosicaoDoInvestimento {
  const PosicaoDoInvestimento({
    required this.investimento,
    required this.aportado,
    required this.resgatado,
    required this.atual,
    required this.estimado,
    required this.hoje,
  });

  final Investimento investimento;
  final int aportado;
  final int resgatado;

  /// Quanto vale hoje: o valor informado, levado até hoje pelos movimentos e
  /// pelo índice.
  final int atual;

  /// Verdadeiro quando [atual] tem rendimento calculado pelo app, e não só o
  /// que a pessoa informou.
  final bool estimado;
  final DateTime hoje;

  /// Aportes menos resgates. Quem resgatou com lucro tirou mais do que pôs, e
  /// aí não há mais nada aplicado.
  int get aplicado => math.max(0, aportado - resgatado);

  /// Tudo que rendeu até hoje, inclusive o que já foi resgatado.
  int get ganho => atual + resgatado - aportado;

  /// Ganho sobre tudo que foi aportado, em fração (0,05 é 5%).
  double? get rentabilidade => aportado > 0 ? ganho / aportado : null;

  /// Falso enquanto não há valor informado nem índice: só se sabe o aplicado.
  bool get temRendimento => investimento.valorAtual != null || estimado;

  bool get encerrado => aportado > 0 && atual == 0;

  int get diasAplicado => math.max(0, diasEntre(investimento.aplicadoEm, hoje));

  /// Estimativa do IR que seria descontado se resgatasse hoje. Só para o que
  /// tem regra simples; fundos e ações ficam sem número. Depois de um resgate
  /// parte do ganho já foi tributada, e não há como saber quanto.
  int? get irEstimado {
    if (investimento.tipo.tributacao == Tributacao.naoEstima) return null;
    if (investimento.tipo.tributacao == Tributacao.isenta) return 0;
    if (resgatado > 0) return null;
    if (ganho <= 0) return 0;
    return (ganho * aliquotaDeIr(diasAplicado)).round();
  }

  int? get liquidoEstimado {
    final ir = irEstimado;
    return ir == null ? null : atual - ir;
  }

  /// Quanto valeria no vencimento, só para o prefixado, onde a conta é
  /// exata: o resto depende de índices que ainda não existem.
  int? get projecaoNoVencimento {
    final vence = investimento.vencimento;
    final taxa = investimento.taxa;
    if (investimento.indexador != Indexador.prefixado ||
        vence == null ||
        taxa == null ||
        aplicado <= 0) {
      return null;
    }
    final dias = diasEntre(investimento.aplicadoEm, vence);
    if (dias <= 0) return null;
    return (aplicado * math.pow(1 + taxa / 10000, dias / 365)).round();
  }

  Resgate get resgate {
    final vence = investimento.vencimento;
    if (vence != null && !hoje.isBefore(vence)) return Resgate.vencido;
    final carencia = investimento.carenciaAte;
    if (carencia != null && hoje.isBefore(carencia)) return Resgate.naCarencia;
    return investimento.liquidezDiaria ? Resgate.diario : Resgate.liberado;
  }

  /// Dias até o vencimento; negativo se já passou. Nulo sem prazo.
  int? get diasParaVencer => switch (investimento.vencimento) {
    final DateTime vence => diasEntre(hoje, vence),
    null => null,
  };
}

/// "110% do CDI", "12,5% ao ano". Sem taxa, só o nome do indexador.
String rotuloDaTaxa(Investimento investimento) {
  final taxa = investimento.taxa;
  if (taxa == null || investimento.indexador == Indexador.variavel) {
    return investimento.indexador.rotulo.replaceFirst('% ', '');
  }
  final inteira = taxa ~/ 100;
  final resto = taxa % 100;
  final numero = resto == 0
      ? '$inteira'
      : '$inteira,${resto.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '')}';
  return '$numero${investimento.indexador.rotulo}';
}

/// "em 1 ano e 2 meses", "em 12 dias", "hoje", "há 3 dias".
String prazoPorExtenso(int dias) {
  if (dias == 0) return 'hoje';
  final n = dias.abs();
  final texto = n >= 60
      ? _anosEMeses(n)
      : n == 1
      ? '1 dia'
      : '$n dias';
  return dias < 0 ? 'há $texto' : 'em $texto';
}

String _anosEMeses(int dias) {
  final meses = (dias / 30.4).round();
  final anos = meses ~/ 12;
  final resto = meses % 12;
  final a = anos == 0 ? '' : (anos == 1 ? '1 ano' : '$anos anos');
  final m = resto == 0 ? '' : (resto == 1 ? '1 mês' : '$resto meses');
  return [a, m].where((t) => t.isNotEmpty).join(' e ');
}

PosicaoDoInvestimento posicaoDoInvestimento(
  Investimento investimento,
  Iterable<MovimentoDeInvestimento> movimentos,
  DateTime hoje, {
  Indices indices = const {},
}) {
  final dia = somenteDia(hoje);
  final meus = [
    for (final m in movimentos)
      if (m.investimentoId == investimento.id) m,
  ];
  final atual = _valorEm(
    investimento,
    meus,
    _ultimoInformado(investimento, dia),
    indices,
    dia,
  );
  return PosicaoDoInvestimento(
    investimento: investimento,
    aportado: meus.fold(0, (s, m) => s + math.max(0, m.valor)),
    resgatado: meus.fold(0, (s, m) => s + math.max(0, -m.valor)),
    atual: atual.valor,
    estimado: atual.estimado,
    hoje: dia,
  );
}

_Informado? _ultimoInformado(Investimento investimento, DateTime hoje) =>
    switch (investimento.valorAtual) {
      final int valor => (dia: investimento.atualizadoEm ?? hoje, valor: valor),
      null => null,
    };

/// Um dia da evolução: quanto estava aplicado e quanto valia.
class PontoDaEvolucao {
  const PontoDaEvolucao(this.dia, this.aplicado, this.valor);

  final DateTime dia;

  /// Aportes menos resgates; negativo quando já se tirou mais do que pôs.
  final int aplicado;
  final int valor;

  int get ganho => valor - aplicado;
}

/// Evolução de um ou mais investimentos, de uma data de movimento ou de valor
/// informado à outra, terminando em [hoje].
///
/// O valor de cada dia segue a mesma conta da posição de hoje, a partir do
/// último valor informado até ali. Quando o app estima o rendimento, cada
/// começo de mês também vira um ponto, para a curva aparecer.
List<PontoDaEvolucao> evolucaoDosInvestimentos({
  required List<Investimento> investimentos,
  required List<MovimentoDeInvestimento> movimentos,
  required List<ValorDeInvestimento> valores,
  required DateTime hoje,
  Indices indices = const {},
}) {
  final fim = somenteDia(hoje);
  final ids = {for (final i in investimentos) i.id};
  final movs = [
    for (final m in movimentos)
      if (ids.contains(m.investimentoId)) m,
  ];
  // Quem apagou o valor atual voltou a valer o aplicado: os pontos antigos
  // ficam guardados, mas não contam. Quem só tem o do cadastro entra com ele.
  final pontos = <int, List<_Informado>>{};
  for (final i in investimentos) {
    final informado = _ultimoInformado(i, fim);
    final meus = [
      if (informado != null)
        for (final v in valores)
          if (v.investimentoId == i.id) (dia: v.data, valor: v.valor),
    ];
    if (meus.isEmpty && informado != null) meus.add(informado);
    pontos[i.id] = meus..sort((a, b) => a.dia.compareTo(b.dia));
  }

  _Valor valorEm(Investimento i, DateTime dia) => _valorEm(
    i,
    movs.where((m) => m.investimentoId == i.id),
    pontos[i.id]!.where((p) => !p.dia.isAfter(dia)).lastOrNull,
    indices,
    dia,
  );

  final dias = {
    for (final m in movs) somenteDia(m.data),
    for (final lista in pontos.values)
      for (final p in lista) somenteDia(p.dia),
    fim,
  }.where((d) => !d.isAfter(fim)).toSet();
  if (investimentos.any((i) => valorEm(i, fim).estimado)) {
    final inicio = dias.reduce((a, b) => a.isBefore(b) ? a : b);
    var mes = DateTime(inicio.year, inicio.month + 1);
    while (mes.isBefore(fim)) {
      dias.add(mes);
      mes = DateTime(mes.year, mes.month + 1);
    }
  }

  return [
    for (final dia in dias.toList()..sort())
      PontoDaEvolucao(
        dia,
        movs
            .where((m) => !m.data.isAfter(dia))
            .fold(0, (soma, m) => soma + m.valor),
        investimentos.fold(0, (soma, i) => soma + valorEm(i, dia).valor),
      ),
  ];
}
