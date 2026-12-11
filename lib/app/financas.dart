import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dominio/financeiro.dart';
import 'provedores.dart';

final dadosFinanceirosProvider = Provider<DadosFinanceiros?>((ref) {
  final boletos = ref.watch(boletosProvider).value;
  final cobrancas = ref.watch(cobrancasProvider).value;
  final parcelas = ref.watch(parcelasProvider).value;
  final recebimentos = ref.watch(recebimentosProvider).value;
  final entradas = ref.watch(entradasProvider).value;
  final categorias = ref.watch(categoriasProvider).value;
  final cartoes = ref.watch(cartoesProvider).value;
  final pagamentos = ref.watch(pagamentosDeGrupoProvider).value ?? const [];
  final guardado = ref.watch(movimentosDeReservaProvider).value ?? const [];
  final eu = (ref.watch(pessoasProvider).value ?? const [])
      .where((p) => p.ehEu)
      .firstOrNull;
  final compartilhadas = ref.watch(parcelasRecebidasProvider).value ?? const [];
  if (boletos == null ||
      cobrancas == null ||
      parcelas == null ||
      recebimentos == null ||
      entradas == null ||
      categorias == null ||
      cartoes == null) {
    return null;
  }
  return DadosFinanceiros(
    boletos: boletos,
    cobrancas: cobrancas,
    parcelas: parcelas,
    recebimentos: recebimentos,
    entradas: entradas,
    categorias: categorias,
    cartoes: cartoes,
    compartilhadas: compartilhadas,
    pagamentosDeGrupo: pagamentos,
    movimentosDeReserva: guardado,
    eu: eu?.id,
  );
});

class PessoaDasFinancas extends Notifier<int?> {
  @override
  int? build() => null;

  void escolher(int? id) => state = id;
}

final pessoaDasFinancasProvider = NotifierProvider<PessoaDasFinancas, int?>(
  PessoaDasFinancas.new,
);

class UsoDoOrcamento {
  const UsoDoOrcamento({
    required this.categoria,
    required this.gasto,
    required this.limite,
  });

  final String categoria;
  final int gasto;
  final int limite;

  double get proporcao => gasto / limite;

  bool get estourou => gasto > limite;

  /// Quanto passou do limite; zero enquanto não passou.
  int get excedente => estourou ? gasto - limite : 0;
}

List<UsoDoOrcamento> usoDoOrcamento(DadosFinanceiros dados, DateTime mes) {
  final gastos = financasDoMes(dados, mes).porCategoria;
  return [
    for (final categoria in dados.categorias)
      if (categoria.limiteMensal case final limite?)
        UsoDoOrcamento(
          categoria: categoria.nome,
          gasto: gastos[categoria.nome] ?? 0,
          limite: limite,
        ),
  ]..sort((a, b) => b.proporcao.compareTo(a.proporcao));
}

/// Categorias que pedem atenção no mês: as que passaram do limite e as que já
/// usaram [alerta] dele (80% por padrão, a mesma régua do aviso do Início).
/// Avisar só depois de estourar é tarde para mudar o mês; aos 80% ainda dá.
/// Vêm na ordem de [usoDoOrcamento], a mais apertada primeiro.
List<UsoDoOrcamento> orcamentosEstourados(
  DadosFinanceiros dados,
  DateTime mes, {
  double alerta = 0.8,
}) => [
  for (final uso in usoDoOrcamento(dados, mes))
    if (uso.proporcao >= alerta) uso,
];
