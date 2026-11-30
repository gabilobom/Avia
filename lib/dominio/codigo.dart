String apenasDigitos(String texto) => texto.replaceAll(RegExp(r'\D'), '');

const tamanhoCodigoBarras = 44;
const tamanhosLinhaDigitavel = {47, 48};

bool codigoTemTamanhoValido(String digitos) =>
    digitos.length == tamanhoCodigoBarras ||
    tamanhosLinhaDigitavel.contains(digitos.length);
