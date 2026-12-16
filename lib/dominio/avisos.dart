import '../core/datas.dart';
import '../core/dinheiro.dart';
import '../dados/banco.dart';
import 'investimentos.dart';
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
    this.repetirACadaHoras = 0,
    this.insistir = false,
  });

  /// De quantas em quantas horas o aviso toca de novo no mesmo dia, como um
  /// despertador, enquanto a conta vence hoje ou está vencida e não foi paga.
  /// Zero é só o aviso da hora escolhida.
  final int repetirACadaHoras;
  static const opcoesDeRepeticao = [0, 1, 2, 3, 4];

  /// Última hora em que o aviso repetido ainda toca: de madrugada ninguém
  /// quer ser acordado por conta atrasada.
  static const horaLimiteDaRepeticao = 21;

  /// Só quantos dias à frente repetem no mesmo dia: cada repetição é um
  /// alarme agendado e o Android limita quantos o app pode ter. O resto dos
  /// dias fica só com o aviso da hora escolhida, e o app renova isto toda vez
  /// que é aberto.
  static const diasComRepeticao = 3;

  /// Com dias escolhidos, continua avisando todo dia a partir do primeiro
  /// deles até pagar, em vez de só nos dias marcados. No modo "dias antes"
  /// isso já é assim.
  final bool insistir;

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
    int? repetirACadaHoras,
    bool? insistir,
  }) => ConfigAvisos(
    repetirACadaHoras: repetirACadaHoras ?? this.repetirACadaHoras,
    insistir: insistir ?? this.insistir,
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
      : config.diasEscolhidos.contains(faltam) ||
            (config.insistir &&
                faltam <=
                    config.diasEscolhidos.reduce((a, b) => a > b ? a : b));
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

/// Dias antes do vencimento de um investimento em que o aviso toca: dá tempo
/// de decidir se renova, resgata ou troca de aplicação.
const diasAvisoDeInvestimento = [7, 1, 0];

/// Vencimento e fim da carência de um investimento meu que ainda tem dinheiro
/// aplicado. Depois da data não insiste: não há conta atrasada aqui.
_Linha? _linhaDoInvestimento(Investimento investimento, DateTime dia) {
  final nome = investimento.nome;
  if (investimento.vencimento case final vence?) {
    final faltam = _diasEntre(dia, vence);
    if (faltam == 0) return _Linha(3, 'Avia! $nome vence hoje.');
    if (diasAvisoDeInvestimento.contains(faltam)) {
      return _Linha(
        3,
        'Avia! $nome vence ${faltam == 1 ? 'amanhã' : 'em $faltam dias'}.',
      );
    }
  }
  if (investimento.carenciaAte case final libera?
      when !investimento.liquidezDiaria &&
          _diasEntre(dia, libera) == 0 &&
          investimento.vencimento != libera) {
    return _Linha(3, 'Avia! $nome já pode ser resgatado.');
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

/// Identificador estável do aviso adiado de um item. Não pode usar
/// `hashCode`, que o Dart não promete manter igual entre execuções: o mesmo
/// item precisa cair no mesmo id para o novo adiamento substituir o antigo.
int idDoAdiamento(String item) {
  var hash = 2166136261;
  for (final unidade in item.codeUnits) {
    hash = ((hash ^ unidade) * 16777619) & 0x7fffffff;
  }
  return 2000 + hash % 100000;
}

const _primeiroIdDeRepeticao = 100;
const _repeticoesPorDia = 20;

List<Aviso> planejarAvisos({
  required List<BoletoDetalhado> boletos,
  required List<CobrancaDetalhada> cobrancas,
  required DateTime agora,
  required ConfigAvisos config,
  List<Entrada> entradas = const [],
  List<CartaoDeCredito> cartoes = const [],
  List<Investimento> investimentos = const [],
  List<MovimentoDeInvestimento> movimentosDeInvestimento = const [],
  Map<String, DateTime> adiados = const {},
}) {
  if (!config.ativos) return const [];
  final hoje = somenteDia(agora);
  final avisos = <Aviso>[];
  // Só o que é meu e ainda tem dinheiro aplicado: resgatado não vence.
  final comDinheiro = [
    for (final investimento in investimentos)
      if (investimento.pessoaId == null &&
          posicaoDoInvestimento(
                investimento,
                movimentosDeInvestimento,
                hoje,
              ).atual >
              0)
        investimento,
  ];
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
    // A hora do aviso do dia pode já ter passado e ainda faltar repetição
    // dele (as 15h, as 18h): só o aviso principal fica de fora.
    final principalJaPassou = !quando.isAfter(agora);
    final linhas = [
      for (final item in boletos) ?_linhaDoBoleto(item, dia, config),
      for (final item in cobrancas) ?_linhaDaCobranca(item, dia),
      for (final entrada in entradas) ?_linhaDaEntrada(entrada, dia),
      // Fechamento só do meu cartão: não tenho o que lançar no de outra
      // pessoa antes de fechar.
      for (final cartao in cartoes)
        if (cartao.pessoaId == null) ?_linhaDoCartao(cartao, dia),
      for (final investimento in comDinheiro)
        ?_linhaDoInvestimento(investimento, dia),
      ?_resumoDoMes(boletos, cobrancas, dia),
    ]..sort((a, b) => a.prioridade.compareTo(b.prioridade));
    if (linhas.isEmpty) continue;
    final itens = {for (final linha in linhas) ?linha.item};
    final restantes = linhas.length - _linhasPorAviso;
    // O despertador: o que vence hoje ou já venceu e continua em aberto toca
    // de novo de tantas em tantas horas, até a hora limite.
    final urgentes = [
      for (final linha in linhas)
        if (linha.prioridade <= 1 && linha.item != null) linha,
    ];
    if (config.repetirACadaHoras > 0 &&
        i < ConfigAvisos.diasComRepeticao &&
        urgentes.isNotEmpty) {
      final itensUrgentes = {for (final linha in urgentes) ?linha.item};
      final limite = DateTime(
        dia.year,
        dia.month,
        dia.day,
        ConfigAvisos.horaLimiteDaRepeticao,
      );
      for (var k = 1; k < _repeticoesPorDia; k++) {
        final repeticao = quando.add(
          Duration(hours: config.repetirACadaHoras * k),
        );
        if (repeticao.isAfter(limite)) break;
        if (!repeticao.isAfter(agora)) continue;
        avisos.add(
          Aviso(
            id: _primeiroIdDeRepeticao + i * _repeticoesPorDia + k,
            quando: repeticao,
            titulo: urgentes.length == 1
                ? 'Avia! Ainda em aberto'
                : 'Avia! ${urgentes.length} ainda em aberto',
            corpo: [
              for (final linha in urgentes.take(_linhasPorAviso)) linha.texto,
              if (urgentes.length > _linhasPorAviso)
                'E mais ${urgentes.length - _linhasPorAviso}.',
            ].join('\n'),
            acao: itensUrgentes.length == 1 ? itensUrgentes.single : null,
            pix:
                itensUrgentes.length == 1 &&
                boletosPix.contains(itensUrgentes.single),
          ),
        );
      }
    }
    if (principalJaPassou) continue;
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
  avisos.addAll(_avisosAdiados(boletos, cobrancas, agora, adiados));
  return avisos..sort((a, b) => a.quando.compareTo(b.quando));
}

/// Um aviso por item que a pessoa adiou. Quem já foi pago ou recebido sai: o
/// adiamento guarda só a hora, e o item é quem diz se ainda há o que lembrar.
List<Aviso> _avisosAdiados(
  List<BoletoDetalhado> boletos,
  List<CobrancaDetalhada> cobrancas,
  DateTime agora,
  Map<String, DateTime> adiados,
) {
  if (adiados.isEmpty) return const [];
  final abertos = <String, ({String texto, bool pix})>{
    for (final item in boletos)
      if (item.boleto.pagoEm == null)
        'boleto:${item.boleto.id}': (
          texto: item.boleto.descricao,
          pix: item.ehPix,
        ),
    for (final item in cobrancas)
      if (item.saldo > 0)
        'cobranca:${item.cobranca.id}': (
          texto: '${item.pessoa.nome} · ${item.titulo}',
          pix: false,
        ),
  };
  return [
    for (final MapEntry(key: chave, value: quando) in adiados.entries)
      if (quando.isAfter(agora) && abertos.containsKey(chave))
        Aviso(
          id: idDoAdiamento(chave),
          quando: quando,
          titulo: 'Avia! Lembrete adiado',
          corpo: 'Você adiou este lembrete: ${abertos[chave]!.texto}.',
          acao: chave,
          pix: abertos[chave]!.pix,
        ),
  ];
}

/// Opções de por quanto tempo adiar um lembrete: o que a pessoa vê ao tocar em
/// "Adiar" no aviso. Opção que já passou não aparece (às 22h não há "hoje à
/// noite"), e "amanhã" usa a hora de aviso escolhida nos ajustes.
List<(String, DateTime)> opcoesDeAdiamento(
  DateTime agora,
  ConfigAvisos config,
) {
  final noite = DateTime(agora.year, agora.month, agora.day, 20);
  final amanha = somarDias(somenteDia(agora), 1);
  String hora(int h, int m) =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  return [
    ('Daqui a 1 hora', agora.add(const Duration(hours: 1))),
    ('Daqui a 3 horas', agora.add(const Duration(hours: 3))),
    // Só oferece a noite quando ela é depois de "daqui a 3 horas": senão
    // seriam duas opções quase iguais.
    if (noite.isAfter(agora.add(const Duration(hours: 3))))
      ('Hoje às 20:00', noite),
    (
      'Amanhã às ${hora(config.hora, config.minuto)}',
      DateTime(
        amanha.year,
        amanha.month,
        amanha.day,
        config.hora,
        config.minuto,
      ),
    ),
  ];
}
