/// Ligado na versão da Play Store com `--dart-define=LOJA=true`. Esconde a
/// leitura do Gmail, que exige uma verificação demorada do Google em app
/// público.
const versaoDaLoja = bool.fromEnvironment('LOJA');

final politicaDePrivacidade = Uri.parse(
  'https://gabilobom.github.io/Avia/privacidade.html',
);
