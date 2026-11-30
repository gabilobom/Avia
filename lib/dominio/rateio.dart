import 'parcelamento.dart';

class Cota {
  const Cota({required this.pessoaId, required this.pessoas});

  final int pessoaId;
  final int pessoas;
}

const maximoDeCotas = 99;

List<Parte> ratearPorCotas({
  required int total,
  required List<Cota> cotas,
  required int minhaId,
}) {
  final soma = cotas.fold(0, (s, c) => s + c.pessoas);
  if (total <= 0 ||
      soma <= 0 ||
      cotas.any((c) => c.pessoas < 1 || c.pessoas > maximoDeCotas)) {
    throw ArgumentError('Rateio inválido');
  }
  final ordem = [
    ...cotas.where((c) => c.pessoaId != minhaId),
    ...cotas.where((c) => c.pessoaId == minhaId),
  ];
  final porCabeca = dividirEmPartes(total, soma);
  var inicio = 0;
  return [
    for (final cota in ordem)
      Parte(
        pessoaId: cota.pessoaId,
        valor: porCabeca
            .skip((inicio += cota.pessoas) - cota.pessoas)
            .take(cota.pessoas)
            .fold(0, (s, v) => s + v),
      ),
  ];
}
