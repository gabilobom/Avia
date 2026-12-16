import 'dart:math' as math;

import '../core/datas.dart';
import '../dados/banco.dart';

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

/// Um investimento com tudo que se calcula a partir dos movimentos e do valor
/// que a pessoa informou. Tudo em centavos.
class PosicaoDoInvestimento {
  const PosicaoDoInvestimento({
    required this.investimento,
    required this.aplicado,
    required this.hoje,
  });

  final Investimento investimento;

  /// Aportes menos resgates.
  final int aplicado;
  final DateTime hoje;

  /// Sem valor informado, vale o que foi aplicado: não inventa rendimento.
  int get atual => investimento.valorAtual ?? aplicado;

  int get ganho => atual - aplicado;

  /// Ganho sobre o aplicado, em fração (0,05 é 5%). Nulo sem base de cálculo.
  double? get rentabilidade => aplicado > 0 ? ganho / aplicado : null;

  int get diasAplicado =>
      math.max(0, hoje.difference(investimento.aplicadoEm).inDays);

  /// Estimativa do IR que seria descontado se resgatasse hoje. Só para o que
  /// tem regra simples; fundos e ações ficam sem número.
  int? get irEstimado {
    if (investimento.tipo.tributacao == Tributacao.naoEstima) return null;
    if (investimento.tipo.tributacao == Tributacao.isenta || ganho <= 0) {
      return 0;
    }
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
    final dias = vence.difference(investimento.aplicadoEm).inDays;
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
  int? get diasParaVencer => investimento.vencimento?.difference(hoje).inDays;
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
  DateTime hoje,
) => PosicaoDoInvestimento(
  investimento: investimento,
  aplicado: movimentos
      .where((m) => m.investimentoId == investimento.id)
      .fold(0, (soma, m) => soma + m.valor),
  hoje: somenteDia(hoje),
);
