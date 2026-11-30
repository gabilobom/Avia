import '../core/datas.dart';
import 'modelos.dart';

class ConfigAvisos {
  const ConfigAvisos({
    this.ativos = true,
    this.hora = 9,
    this.minuto = 0,
    this.diasAntes = 2,
  });

  final int diasAntes;
  static const opcoesDeDiasAntes = [0, 1, 2, 3, 5, 7];

  final bool ativos;
  final int hora;
  final int minuto;

  static const diasParaPedirCodigo = 7;
  static const diasParaEnviar = 5;
  static const diasParaCobrar = 5;

  ConfigAvisos copiar({bool? ativos, int? hora, int? minuto, int? diasAntes}) =>
      ConfigAvisos(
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
  });

  final int id;
  final DateTime quando;
  final String titulo;
  final String corpo;
}

const diasAgendados = 30;
const _linhasPorAviso = 6;

int _diasEntre(DateTime de, DateTime ate) => DateTime.utc(
  ate.year,
  ate.month,
  ate.day,
).difference(DateTime.utc(de.year, de.month, de.day)).inDays;

(int, String)? _linhaDoBoleto(
  BoletoDetalhado item,
  DateTime dia,
  int diasAntes,
) {
  final boleto = item.boleto;
  if (boleto.pagoEm != null) return null;
  final conta = boleto.descricao;
  final responsavel = item.responsavel;
  final outra = responsavel != null && !responsavel.ehEu ? responsavel : null;
  final faltam = _diasEntre(dia, boleto.vencimento);

  if (faltam < 0) return (0, 'Vixe, venceu: $conta.');
  if (faltam == 0) {
    return boleto.enviadoEm != null && outra != null
        ? (1, 'Avia! Confira se ${outra.nome} pagou: $conta.')
        : (1, 'Avia! $conta vence hoje.');
  }
  if (faltam <= diasAntes) {
    final prazo = faltam == 1 ? 'amanhã' : 'em $faltam dias';
    final pendencia = item.codigo == null ? ' Falta o código.' : '';
    return (2, 'Avia! $conta vence $prazo.$pendencia');
  }
  if (item.codigo == null) {
    return faltam <= ConfigAvisos.diasParaPedirCodigo
        ? (2, 'Eita, falta o código de barras: $conta.')
        : null;
  }
  if (outra != null &&
      boleto.enviadoEm == null &&
      faltam <= ConfigAvisos.diasParaEnviar) {
    return (3, 'Avia! Envie $conta para ${outra.nome}.');
  }
  return null;
}

(int, String)? _linhaDaCobranca(CobrancaDetalhada item, DateTime dia) {
  if (item.saldo == 0) return null;
  final quem = item.pessoa.nome;
  final faltam = _diasEntre(dia, item.cobranca.vencimento);

  if (faltam < 0) return (0, 'Vixe, atrasou: $quem · ${item.titulo}.');
  if (faltam == 0) {
    return (1, 'Avia! Confira se $quem pagou: ${item.titulo}.');
  }
  if (item.cobranca.enviadaEm == null &&
      faltam <= ConfigAvisos.diasParaCobrar) {
    return (3, 'Hora de cobrar $quem: ${item.titulo}.');
  }
  return null;
}

List<Aviso> planejarAvisos({
  required List<BoletoDetalhado> boletos,
  required List<CobrancaDetalhada> cobrancas,
  required DateTime agora,
  required ConfigAvisos config,
}) {
  if (!config.ativos) return const [];
  final hoje = somenteDia(agora);
  final avisos = <Aviso>[];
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
      for (final item in boletos) ?_linhaDoBoleto(item, dia, config.diasAntes),
      for (final item in cobrancas) ?_linhaDaCobranca(item, dia),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    if (linhas.isEmpty) continue;
    final restantes = linhas.length - _linhasPorAviso;
    avisos.add(
      Aviso(
        id: i,
        quando: quando,
        titulo: linhas.length == 1
            ? 'Avia!'
            : 'Avia! ${linhas.length} pendências',
        corpo: [
          for (final linha in linhas.take(_linhasPorAviso)) linha.$2,
          if (restantes > 0) 'E mais $restantes.',
        ].join('\n'),
      ),
    );
  }
  return avisos;
}
