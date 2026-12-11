import '../dados/banco.dart';
import 'modelos.dart';

class ParcelaDoCartao {
  const ParcelaDoCartao({required this.compra, required this.parcela});

  final Compra compra;
  final Parcela parcela;
}

class ItemDaFatura {
  const ItemDaFatura({
    required this.compra,
    required this.parcela,
    required this.valor,
  });

  final Compra compra;
  final Parcela parcela;
  final int valor;

  String get titulo => compra.qtdParcelas > 1
      ? '${compra.descricao} (${parcela.numero}/${compra.qtdParcelas})'
      : compra.descricao;
}

class PartePorPessoa {
  PartePorPessoa(this.pessoa, {this.minha = false});

  final Pessoa? pessoa;
  final bool minha;
  final itens = <ItemDaFatura>[];

  int get total => itens.fold(0, (soma, i) => soma + i.valor);
}

class FaturaEstratificada {
  const FaturaEstratificada({required this.competencia, required this.partes});

  final String competencia;
  final List<PartePorPessoa> partes;

  int get total => partes.fold(0, (soma, p) => soma + p.total);
}

List<FaturaEstratificada> estratificarFaturas({
  required List<ParcelaDoCartao> parcelas,
  required List<CobrancaDetalhada> cobrancas,
  required Pessoa? eu,
}) {
  final porParcela = <int, List<CobrancaDetalhada>>{};
  for (final cobranca in cobrancas) {
    porParcela.putIfAbsent(cobranca.parcela.id, () => []).add(cobranca);
  }
  final porCompetencia = <String, Map<int?, PartePorPessoa>>{};
  for (final item in parcelas) {
    final partes = porCompetencia.putIfAbsent(
      item.parcela.competencia,
      () => {},
    );
    final dasOutras = porParcela[item.parcela.id] ?? const [];
    var restante = item.parcela.valor;
    for (final cobranca in dasOutras) {
      partes
          .putIfAbsent(
            cobranca.pessoa.id,
            () => PartePorPessoa(cobranca.pessoa),
          )
          .itens
          .add(
            ItemDaFatura(
              compra: item.compra,
              parcela: item.parcela,
              valor: cobranca.cobranca.valor,
            ),
          );
      restante -= cobranca.cobranca.valor;
    }
    // Estorno tem parcela negativa e também é minha parte: `!= 0`, não `> 0`.
    if (restante != 0) {
      partes
          .putIfAbsent(null, () => PartePorPessoa(eu, minha: true))
          .itens
          .add(
            ItemDaFatura(
              compra: item.compra,
              parcela: item.parcela,
              valor: restante,
            ),
          );
    }
  }
  final competencias = porCompetencia.keys.toList()..sort();
  return [
    for (final competencia in competencias)
      FaturaEstratificada(
        competencia: competencia,
        partes:
            [
              for (final parte in porCompetencia[competencia]!.values)
                parte
                  ..itens.sort(
                    (a, b) =>
                        a.compra.dataCompra.compareTo(b.compra.dataCompra),
                  ),
            ]..sort((a, b) {
              if (a.pessoa == null) return -1;
              if (b.pessoa == null) return 1;
              return b.total.compareTo(a.total);
            }),
      ),
  ];
}
