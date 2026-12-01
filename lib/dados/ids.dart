import 'dart:math';

final _sorteio = Random.secure();

const _base = 17592186044416;
const _faixa = 4294967296;

int novoId() =>
    _base + _sorteio.nextInt(1 << 20) * _faixa + _sorteio.nextInt(_faixa);
