import '../core/datas.dart';
import '../core/dinheiro.dart';
import '../dados/banco.dart';
import 'recorrencia.dart';
import 'mensagens.dart';
import 'modelos.dart';

class ConfigAvisos {
  const ConfigAvisos({
    this.ativos = true,
    this.hora = 9,
    this.minuto = 0,
    this.diasAntes = 2,
    this.diasEscolhidos = const [],
  });

  final List<int> diasEscolhidos;
  static const opcoesDeDiasEscolhidos = [1, 2, 3, 5, 7, 10, 15];

  final int diasAntes;
  static const opcoesDeDiasAntes = [0, 1, 2, 3, 5, 7];

  final bool ativos;
  final int hora;
  final int minuto;

  static const diasParaPedirCodigo = 7;
  static const diasParaEnviar = 5;
  static const diasParaCobrar = 5;

  ConfigAvisos copiar({
    bool? ativos,
    int? hora,
    int? minuto,
    int? diasAntes,
    List<int>? diasEscolhidos,
  }) => ConfigAvisos(
    diasEscolhidos: diasEscolhidos ?? this.diasEscolhidos,
    ativos: ativos ?? this.ativos,
    hora: hora ?? this.hora,
    minuto: minuto ?? this.minuto,
    diasAntes: diasAntes ?? this.diasAntes,
  );
}

class Aviso {
  const Aviso({
    required this.id,
    required this.quando,
    required this.titulo,
    required this.corpo,
    this.acao,
    this.pix = false,
  });

  final String? acao;

  final bool pix;

  final int id;
  final DateTime quando;
  final String titulo;
  final String corpo;
}

const diasAgendados = 30;
const _diasAntesDoFechamento = 3;
const _linhasPorAviso = 6;

int _diasEntre(DateTime de, DateTime ate) => DateTime.utc(
  ate.year,
  ate.month,
  ate.day,
).difference(DateTime.utc(de.year, de.month, de.day)).inDays;

_Linha? _linhaDoBoleto(
  BoletoDetalhado item,
  DateTime dia,
  ConfigAvisos config,
) {
  final diasAntes = config.diasAntes;
  final boleto = item.boleto;
  if (boleto.pagoEm != null) return null;
  final conta = boleto.descricao;
  final responsavel = item.responsavel;
  final outra = responsavel != null && !responsavel.ehEu ? responsavel : null;
  final faltam = _diasEntre(dia, boleto.vencimento);

  if (faltam < 0) {
    return _Linha(0, 'Vixe, venceu: $conta.', 'boleto:${boleto.id}');
  }
  if (faltam == 0) {
    return boleto.enviadoEm != null && outra != null
        ? _Linha(
            1,
            'Avia! Confira se ${outra.nome} pagou: $conta.',
            'boleto:${boleto.id}',
          )
        : _Linha(1, 'Avia! $conta vence hoje.', 'boleto:${boleto.id}');
  }
  final avisaHoje = config.diasEscolhidos.isEmpty
      ? faltam <= diasAntes
      : config.diasEscolhidos.contains(faltam);
  if (avisaHoje) {
    final prazo = faltam == 1 ? 'amanhã' : 'em $faltam dias';
    final pendencia = item.faltaCodigo ? ' Falta o código.' : '';
    return _Linha(
      2,
      'Avia! $conta vence $prazo.$pendencia',
      'boleto:${boleto.id}',
    );
  }
  if (item.faltaCodigo) {
    return faltam <= ConfigAvisos.diasParaPedirCodigo
        ? _Linha(
            2,
            'Eita, falta o código de barras: $conta.',
            'boleto:${boleto.id}',
          )
        : null;
  }
  if (outra != null &&
      boleto.enviadoEm == null &&
      faltam <= ConfigAvisos.diasParaEnviar) {
    return _Linha(
      3,
      'Avia! Envie $conta para ${outra.nome}.',
      'boleto:${boleto.id}',
    );
  }
  return null;
}

_Linha? _linhaDaCobranca(CobrancaDetalhada item, DateTime dia) {
  if (item.saldo == 0) return null;
  final quem = item.pessoa.nome;
  final faltam = _diasEntre(dia, item.cobranca.vencimento);

  if (faltam < 0) {
    return _Linha(
      0,
      'Vixe, atrasou: $quem · ${item.titulo}.',
      'cobranca:${item.cobranca.id}',
    );
  }
  if (faltam == 0) {
    return _Linha(
      1,
      'Avia! Confira se $quem pagou: ${item.titulo}.',
      'cobranca:${item.cobranca.id}',
    );
  }
  if (item.cobranca.enviadaEm == null &&
      faltam <= ConfigAvisos.diasParaCobrar) {
    return _Linha(
      3,
      'Hora de cobrar $quem: ${item.titulo}.',
      'cobranca:${item.cobranca.id}',
    );
  }
  return null;
}

class _Linha {
  const _Linha(this.prioridade, this.texto, [this.item]);

  final int prioridade;
  final String texto;
  final String? item;
}

_Linha? _linhaDoCartao(CartaoDeCredito cartao, DateTime dia) {
  for (final mes in [dia, DateTime(dia.year, dia.month + 1)]) {
    final fecha = dataNaCompetencia(competenciaDe(mes), cartao.fechamento);
    final faltam = _diasEntre(dia, fecha);
    if (faltam == 0) {
      return _Linha(3, 'A fatura do ${cartao.nome} fecha hoje.');
    }
    if (faltam == _diasAntesDoFechamento) {
      return _Linha(
        3,
        'A fatura do ${cartao.nome} fecha em $_diasAntesDoFechamento dias.',
      );
    }
  }
  return null;
}

_Linha? _linhaDaEntrada(Entrada entrada, DateTime dia) {
  if (entrada.tipo != TipoDeEntrada.salario || entrada.data != dia) return null;
  return _Linha(4, 'Pai d\'égua! Hoje cai: ${entrada.descricao}.');
}

_Linha? _resumoDoMes(
  List<BoletoDetalhado> boletos,
  List<CobrancaDetalhada> cobrancas,
  DateTime dia,
) {
  if (dia.day != 1) return null;
  bool doMes(DateTime data) => data.year == dia.year && data.month == dia.month;
  final contas = boletos
      .where((b) => b.boleto.pagoEm == null && doMes(b.boleto.vencimento))
      .toList();
  final total = contas.fold(0, (s, b) => s + (b.boleto.valorCentavos ?? 0));
  final receber = cobrancas
      .where((c) => doMes(c.cobranca.vencimento))
      .fold(0, (s, c) => s + c.saldo);
  if (contas.isEmpty && receber == 0) return null;
  return _Linha(
    5,
    'Mês novo: ${contas.length} conta(s) em ${nomeDoMes(dia)}, '
    '${formatarCentavos(total)} a pagar e ${formatarCentavos(receber)} '
    'a receber.',
  );
}

List<Aviso> planejarAvisos({
  required List<BoletoDetalhado> boletos,
  required List<CobrancaDetalhada> cobrancas,
  required DateTime agora,
  required ConfigAvisos config,
  List<Entrada> entradas = const [],
  List<CartaoDeCredito> cartoes = const [],
}) {
  if (!config.ativos) return const [];
  final hoje = somenteDia(agora);
  final avisos = <Aviso>[];
  final boletosPix = {
    for (final item in boletos)
      if (item.ehPix) 'boleto:${item.boleto.id}',
  };
  for (var i = 0; i < diasAgendados; i++) {
    final dia = somarDias(hoje, i);
    final quando = DateTime(
      dia.year,
      dia.month,
      dia.day,
      config.hora,
      config.minuto,
    );
    if (!quando.isAfter(agora)) continue;
    final linhas = [
      for (final item in boletos) ?_linhaDoBoleto(item, dia, config),
      for (final item in cobrancas) ?_linhaDaCobranca(item, dia),
      for (final entrada in entradas) ?_linhaDaEntrada(entrada, dia),
      for (final cartao in cartoes) ?_linhaDoCartao(cartao, dia),
      ?_resumoDoMes(boletos, cobrancas, dia),
    ]..sort((a, b) => a.prioridade.compareTo(b.prioridade));
    if (linhas.isEmpty) continue;
    final itens = {for (final linha in linhas) ?linha.item};
    final restantes = linhas.length - _linhasPorAviso;
    avisos.add(
      Aviso(
        id: i,
        quando: quando,
        titulo: linhas.length == 1
            ? 'Avia!'
            : 'Avia! ${linhas.length} lembretes',
        corpo: [
          for (final linha in linhas.take(_linhasPorAviso)) linha.texto,
          if (restantes > 0) 'E mais $restantes.',
        ].join('\n'),
        acao: itens.length == 1 ? itens.single : null,
        pix: itens.length == 1 && boletosPix.contains(itens.single),
      ),
    );
  }
  return avisos;
}
