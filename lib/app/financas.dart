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
  final compartilhadas = ref.watch(parcelasRecebidasProvider).value ?? const [];
  if (boletos == null ||
      cobrancas == null ||
      parcelas == null ||
      recebimentos == null ||
      entradas == null ||
      categorias == null) {
    return null;
  }
  return DadosFinanceiros(
    boletos: boletos,
    cobrancas: cobrancas,
    parcelas: parcelas,
    recebimentos: recebimentos,
    entradas: entradas,
    categorias: categorias,
    compartilhadas: compartilhadas,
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
