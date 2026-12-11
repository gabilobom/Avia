class Parte {
  const Parte({required this.pessoaId, required this.valor});

  final int pessoaId;
  final int valor;
}

class ParcelaPlanejada {
  const ParcelaPlanejada({
    required this.numero,
    required this.vencimento,
    required this.valor,
    required this.partes,
  });

  final int numero;
  final DateTime vencimento;
  final int valor;
  final List<Parte> partes;
}

const maximoDeParcelas = 72;

List<int> dividirEmPartes(int total, int quantidade) => [
  for (var i = 0; i < quantidade; i++)
    total ~/ quantidade + (i < total % quantidade ? 1 : 0),
];

DateTime mesesDepois(DateTime data, int meses) {
  final ultimoDia = DateTime(data.year, data.month + meses + 1, 0).day;
  return DateTime(
    data.year,
    data.month + meses,
    data.day > ultimoDia ? ultimoDia : data.day,
  );
}

List<ParcelaPlanejada> planejarParcelas({
  required int total,
  required int quantidade,
  required DateTime primeiroVencimento,
  required List<Parte> partes,
}) {
  final repartido = partes.fold(0, (soma, p) => soma + p.valor);
  // Total negativo é estorno: crédito na fatura, numa parcela só e sem dividir
  // com ninguém.
  final estorno = total < 0 && quantidade == 1 && partes.isEmpty;
  if ((total <= 0 && !estorno) ||
      quantidade < 1 ||
      quantidade > maximoDeParcelas) {
    throw ArgumentError('Valor ou quantidade de parcelas inválidos');
  }
  if (partes.any((p) => p.valor <= 0) || (!estorno && repartido > total)) {
    throw ArgumentError('A divisão não cabe no valor da compra');
  }

  final valores = dividirEmPartes(total, quantidade);
  final porParcela = List.generate(quantidade, (_) => <Parte>[]);
  var acumulado = 0;
  var anterior = List.filled(quantidade, 0);
  for (final parte in partes) {
    acumulado += parte.valor;
    final atual = dividirEmPartes(acumulado, quantidade);
    for (var i = 0; i < quantidade; i++) {
      final valor = atual[i] - anterior[i];
      if (valor > 0) {
        porParcela[i].add(Parte(pessoaId: parte.pessoaId, valor: valor));
      }
    }
    anterior = atual;
  }

  return [
    for (var i = 0; i < quantidade; i++)
      ParcelaPlanejada(
        numero: i + 1,
        vencimento: mesesDepois(primeiroVencimento, i),
        valor: valores[i],
        partes: porParcela[i],
      ),
  ];
}
