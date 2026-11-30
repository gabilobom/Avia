import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/financeiro.dart';
import 'provedores.dart';

final dadosFinanceirosProvider = Provider<DadosFinanceiros?>((ref) {
  final boletos = ref.watch(boletosProvider).value;
  final cobrancas = ref.watch(cobrancasProvider).value;
  final parcelas = ref.watch(parcelasProvider).value;
  final recebimentos = ref.watch(recebimentosProvider).value;
  final entradas = ref.watch(entradasProvider).value;
  final categorias = ref.watch(categoriasProvider).value;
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
  );
});

class ConfigCartao {
  const ConfigCartao({this.fechamento, this.vencimento});

  final int? fechamento;
  final int? vencimento;

  bool get completo => fechamento != null && vencimento != null;
}

class Cartao extends AsyncNotifier<ConfigCartao> {
  static const _fechamento = 'cartao_fechamento';
  static const _vencimento = 'cartao_vencimento';

  @override
  Future<ConfigCartao> build() async {
    final preferencias = await SharedPreferences.getInstance();
    return ConfigCartao(
      fechamento: preferencias.getInt(_fechamento),
      vencimento: preferencias.getInt(_vencimento),
    );
  }

  Future<void> salvar(ConfigCartao config) async {
    final preferencias = await SharedPreferences.getInstance();
    for (final (chave, valor) in [
      (_fechamento, config.fechamento),
      (_vencimento, config.vencimento),
    ]) {
      if (valor == null) {
        await preferencias.remove(chave);
      } else {
        await preferencias.setInt(chave, valor);
      }
    }
    state = AsyncData(config);
  }
}

final cartaoProvider = AsyncNotifierProvider<Cartao, ConfigCartao>(Cartao.new);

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
