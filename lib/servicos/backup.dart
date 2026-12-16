import 'dart:convert';

import 'package:drift/drift.dart';

import '../dados/banco.dart';

const _identificacao = 'avia';
const _versaoMinima = 4;
const _novasNaVersao5 = {'grupos', 'membrosDoGrupo'};
bool _ausentePermitida(int versao, String nome) =>
    (versao < 5 && _novasNaVersao5.contains(nome)) ||
    (versao < 6 && _novasNaVersao6.contains(nome)) ||
    (versao < 8 && nome == 'cartoesDeCredito') ||
    (versao < 13 && nome == 'contasBancarias') ||
    (versao < 16 && nome == 'transferencias') ||
    (versao < 19 && _novasNaVersao19.contains(nome)) ||
    (versao < 20 && nome == 'valoresDeInvestimento');

const _novasNaVersao19 = {'investimentos', 'movimentosDeInvestimento'};

const _novasNaVersao6 = {
  'reservas',
  'movimentosDeReserva',
  'pagamentosDeGrupo',
  'partesDePagamento',
};

class BackupInvalido implements Exception {
  const BackupInvalido(this.motivo);

  final String motivo;

  @override
  String toString() => motivo;
}

class ConteudoDoBackup {
  const ConteudoDoBackup({
    required this.criadoEm,
    required this.pessoas,
    required this.recorrencias,
    required this.boletos,
    required this.compras,
    required this.parcelas,
    required this.cobrancas,
    required this.recebimentos,
    required this.chaves,
    required this.categorias,
    required this.entradas,
    required this.anexos,
    required this.grupos,
    required this.membros,
    required this.reservas,
    required this.movimentos,
    required this.pagamentos,
    required this.partes,
    required this.cartoes,
    required this.contas,
    required this.transferencias,
    required this.investimentos,
    required this.movimentosDeInvestimento,
    required this.valoresDeInvestimento,
  });

  final List<ValorDeInvestimento> valoresDeInvestimento;

  final List<Investimento> investimentos;
  final List<MovimentoDeInvestimento> movimentosDeInvestimento;

  final List<CartaoDeCredito> cartoes;
  final List<ContaBancaria> contas;
  final List<TransferenciaDeConta> transferencias;

  final List<Reserva> reservas;
  final List<MovimentoDeReserva> movimentos;
  final List<PagamentoDeGrupo> pagamentos;
  final List<ParteDePagamento> partes;

  final List<Grupo> grupos;
  final List<MembroDoGrupo> membros;

  final List<Categoria> categorias;
  final List<Entrada> entradas;
  final List<Anexo> anexos;

  final DateTime criadoEm;
  final List<Pessoa> pessoas;
  final List<Recorrencia> recorrencias;
  final List<Boleto> boletos;
  final List<Compra> compras;
  final List<Parcela> parcelas;
  final List<Cobranca> cobrancas;
  final List<Recebimento> recebimentos;
  final List<ChavePix> chaves;
}

Future<String> gerarBackup(Banco banco, DateTime agora) => banco.transaction(
  () async {
    Future<List<Map<String, dynamic>>> linhas<T extends Table, D>(
      TableInfo<T, D> tabela,
    ) async => [
      for (final linha in await banco.select(tabela).get())
        (linha as DataClass).toJson(),
    ];

    return jsonEncode({
      'app': _identificacao,
      'versao': banco.schemaVersion,
      'criadoEm': agora.toIso8601String(),
      'pessoas': await linhas(banco.pessoas),
      'recorrencias': await linhas(banco.recorrencias),
      'boletos': await linhas(banco.boletos),
      'compras': await linhas(banco.compras),
      'parcelas': await linhas(banco.parcelas),
      'cobrancas': await linhas(banco.cobrancas),
      'recebimentos': await linhas(banco.recebimentos),
      'transferencias': await linhas(banco.transferencias),
      'chavesPix': await linhas(banco.chavesPix),
      'categorias': await linhas(banco.categorias),
      'cartoesDeCredito': await linhas(banco.cartoesDeCredito),
      'contasBancarias': await linhas(banco.contasBancarias),
      'investimentos': await linhas(banco.investimentos),
      'movimentosDeInvestimento': await linhas(banco.movimentosDeInvestimento),
      'valoresDeInvestimento': await linhas(banco.valoresDeInvestimento),
      'grupos': await linhas(banco.grupos),
      'membrosDoGrupo': await linhas(banco.membrosDoGrupo),
      'reservas': await linhas(banco.reservas),
      'movimentosDeReserva': await linhas(banco.movimentosDeReserva),
      'pagamentosDeGrupo': await linhas(banco.pagamentosDeGrupo),
      'partesDePagamento': await linhas(banco.partesDePagamento),
      'entradas': await linhas(banco.entradas),
      'anexos': [
        for (final anexo in await banco.select(banco.anexos).get())
          {...anexo.toJson(), 'dados': base64Encode(anexo.dados)},
      ],
    });
  },
);

ConteudoDoBackup lerBackup(String texto, {required int versaoAtual}) {
  final ConteudoDoBackup conteudo;
  try {
    final dados = jsonDecode(texto) as Map<String, dynamic>;
    if (dados['app'] != _identificacao) {
      throw const BackupInvalido('Este arquivo não é um backup do Avia!.');
    }
    final versao = dados['versao'];
    if (versao is! int || versao < _versaoMinima || versao > versaoAtual) {
      throw const BackupInvalido(
        'Backup de uma versão diferente do app. Atualize o Avia!.',
      );
    }
    List<D> ler<D>(String nome, D Function(Map<String, dynamic>) criar) => [
      for (final linha
          in (dados[nome] ??
                  (_ausentePermitida(dados['versao'] as int, nome)
                      ? const <Object>[]
                      : null))
              as List)
        criar(linha as Map<String, dynamic>),
    ];
    conteudo = ConteudoDoBackup(
      criadoEm: DateTime.parse(dados['criadoEm'] as String),
      pessoas: ler('pessoas', Pessoa.fromJson),
      recorrencias: ler(
        'recorrencias',
        (linha) => Recorrencia.fromJson({'frequencia': 'mensal', ...linha}),
      ),
      boletos: ler(
        'boletos',
        (linha) => Boleto.fromJson({'valorDigitado': false, ...linha}),
      ),
      cartoes: ler('cartoesDeCredito', CartaoDeCredito.fromJson),
      contas: ler(
        'contasBancarias',
        (linha) => ContaBancaria.fromJson({
          'empresa': false,
          'tipo': 'corrente',
          'principal': false,
          ...linha,
        }),
      ),
      compras: ler('compras', Compra.fromJson),
      parcelas: ler('parcelas', Parcela.fromJson),
      cobrancas: ler('cobrancas', Cobranca.fromJson),
      recebimentos: ler('recebimentos', Recebimento.fromJson),
      transferencias: ler('transferencias', TransferenciaDeConta.fromJson),
      investimentos: ler(
        'investimentos',
        (linha) => Investimento.fromJson({
          'tipo': 'cdb',
          'indexador': 'cdi',
          'liquidezDiaria': false,
          ...linha,
        }),
      ),
      valoresDeInvestimento: ler(
        'valoresDeInvestimento',
        ValorDeInvestimento.fromJson,
      ),
      movimentosDeInvestimento: ler(
        'movimentosDeInvestimento',
        MovimentoDeInvestimento.fromJson,
      ),
      chaves: ler('chavesPix', ChavePix.fromJson),
      categorias: ler('categorias', Categoria.fromJson),
      grupos: ler('grupos', Grupo.fromJson),
      membros: ler('membrosDoGrupo', MembroDoGrupo.fromJson),
      reservas: ler('reservas', Reserva.fromJson),
      movimentos: ler('movimentosDeReserva', MovimentoDeReserva.fromJson),
      pagamentos: ler('pagamentosDeGrupo', PagamentoDeGrupo.fromJson),
      partes: ler('partesDePagamento', ParteDePagamento.fromJson),
      entradas: ler(
        'entradas',
        (linha) => Entrada.fromJson({
          'tipo': 'outro',
          'repetir': false,
          'frequencia': 'mensal',
          ...linha,
        }),
      ),
      anexos: ler(
        'anexos',
        (linha) => Anexo.fromJson({
          ...linha,
          'dados': base64Decode(linha['dados'] as String),
        }),
      ),
    );
  } on BackupInvalido {
    rethrow;
  } catch (_) {
    throw const BackupInvalido('O arquivo está incompleto ou corrompido.');
  }
  _conferir(conteudo);
  return conteudo;
}

void _conferir(ConteudoDoBackup c) {
  final valoresValidos =
      c.boletos.every((b) => (b.valorCentavos ?? 0) >= 0) &&
      c.recorrencias.every(
        (r) =>
            (r.valorEstimado ?? 0) >= 0 &&
            r.diaVencimento >= 1 &&
            r.diaVencimento <= 31,
      ) &&
      // Estorno é compra e parcela com valor negativo; zero não existe.
      c.compras.every((x) => x.valorTotal != 0) &&
      c.parcelas.every((x) => x.valor != 0) &&
      c.cobrancas.every((x) => x.valor > 0) &&
      c.recebimentos.every((x) => x.valor > 0) &&
      // Apagar a conta deixa o lado dela nulo (`setNull`): duas contas
      // apagadas dão os dois lados nulos, e isso não pode invalidar o backup
      // inteiro.
      c.transferencias.every(
        (x) =>
            x.valor > 0 &&
            (x.deContaId == null ||
                x.paraContaId == null ||
                x.deContaId != x.paraContaId),
      ) &&
      c.entradas.every((x) => x.valor > 0) &&
      c.movimentosDeInvestimento.every((x) => x.valor != 0) &&
      c.valoresDeInvestimento.every((x) => x.valor >= 0) &&
      c.membros.every((x) => x.cotas > 0) &&
      c.categorias.every((x) => (x.limiteMensal ?? 1) > 0) &&
      c.movimentos.every((x) => x.valor != 0) &&
      c.pagamentos.every((x) => x.valor > 0) &&
      c.partes.every((x) => x.valor >= 0) &&
      c.cartoes.every(
        (x) =>
            x.fechamento >= 1 &&
            x.fechamento <= 31 &&
            x.vencimento >= 1 &&
            x.vencimento <= 31,
      );
  if (!valoresValidos || c.pessoas.where((p) => p.ehEu).length != 1) {
    throw const BackupInvalido('O arquivo tem dados inválidos.');
  }
}

Future<void> restaurarBackup(Banco banco, ConteudoDoBackup c) async {
  try {
    await banco.transaction(() async {
      for (final tabela in <TableInfo>[
        banco.partesDePagamento,
        banco.pagamentosDeGrupo,
        banco.movimentosDeReserva,
        banco.reservas,
        banco.anexos,
        banco.entradas,
        banco.recebimentos,
        banco.transferencias,
        banco.valoresDeInvestimento,
        banco.movimentosDeInvestimento,
        banco.investimentos,
        banco.cobrancas,
        banco.parcelas,
        banco.compras,
        banco.membrosDoGrupo,
        banco.grupos,
        banco.boletos,
        banco.recorrencias,
        banco.contasBancarias,
        banco.cartoesDeCredito,
        banco.chavesPix,
        banco.pessoas,
        banco.categorias,
      ]) {
        await banco.delete(tabela).go();
      }
      await banco.batch((lote) {
        lote
          ..insertAll(banco.categorias, c.categorias)
          ..insertAll(banco.pessoas, c.pessoas)
          ..insertAll(banco.cartoesDeCredito, c.cartoes)
          ..insertAll(banco.contasBancarias, c.contas)
          ..insertAll(banco.recorrencias, c.recorrencias)
          ..insertAll(banco.boletos, c.boletos)
          ..insertAll(banco.grupos, c.grupos)
          ..insertAll(banco.membrosDoGrupo, c.membros)
          ..insertAll(banco.compras, c.compras)
          ..insertAll(banco.parcelas, c.parcelas)
          ..insertAll(banco.cobrancas, c.cobrancas)
          ..insertAll(banco.recebimentos, c.recebimentos)
          ..insertAll(banco.transferencias, c.transferencias)
          ..insertAll(banco.investimentos, c.investimentos)
          ..insertAll(
            banco.movimentosDeInvestimento,
            c.movimentosDeInvestimento,
          )
          ..insertAll(banco.valoresDeInvestimento, c.valoresDeInvestimento)
          ..insertAll(banco.chavesPix, c.chaves)
          ..insertAll(banco.entradas, c.entradas)
          ..insertAll(banco.anexos, c.anexos)
          ..insertAll(banco.reservas, c.reservas)
          ..insertAll(banco.movimentosDeReserva, c.movimentos)
          ..insertAll(banco.pagamentosDeGrupo, c.pagamentos)
          ..insertAll(banco.partesDePagamento, c.partes);
      });
    });
  } catch (_) {
    throw const BackupInvalido(
      'Não foi possível restaurar. Seus dados foram mantidos.',
    );
  }
}
