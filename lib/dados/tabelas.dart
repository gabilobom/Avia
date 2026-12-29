import 'package:drift/drift.dart';

import '../core/datas.dart';

enum QuemArca { familia, eu }

enum TipoDeAnexo { documento, comprovante }

enum Frequencia {
  diaria('Todo dia'),
  semanal('Toda semana'),
  mensal('Todo mês'),
  anual('Todo ano');

  const Frequencia(this.rotulo);
  final String rotulo;
}

enum TipoDeEntrada {
  salario('Salário'),
  extra('Renda extra'),
  reembolso('Reembolso'),
  rendimento('Rendimento'),
  outro('Outro');

  const TipoDeEntrada(this.rotulo);
  final String rotulo;
}

/// Como o rendimento é contratado. O percentual vai em [Investimentos.taxa].
enum Indexador {
  cdi('% do CDI'),
  prefixado('% ao ano'),
  ipca('% ao ano + IPCA'),
  selic('% da Selic'),
  variavel('Rendimento variável');

  const Indexador(this.rotulo);
  final String rotulo;
}

/// Tributação de renda fixa para pessoa física: decide se vale estimar o IR.
enum Tributacao {
  regressiva('IR regressivo'),
  isenta('Isento de IR'),
  naoEstima('Sem estimativa');

  const Tributacao(this.rotulo);
  final String rotulo;
}

enum TipoDeInvestimento {
  cdb('CDB', Tributacao.regressiva),
  tesouro('Tesouro Direto', Tributacao.regressiva),
  lci('LCI', Tributacao.isenta),
  lca('LCA', Tributacao.isenta),
  poupanca('Poupança', Tributacao.isenta),

  /// Caixinha ou cofrinho do banco digital: por baixo costuma ser um CDB.
  cofrinho('Cofrinho', Tributacao.regressiva),
  fundo('Fundo', Tributacao.naoEstima),
  acoes('Ações e FIIs', Tributacao.naoEstima),
  outro('Outro', Tributacao.naoEstima);

  const TipoDeInvestimento(this.rotulo, this.tributacao);
  final String rotulo;
  final Tributacao tributacao;
}

@DataClassName('Investimento')
class Investimentos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 80)();
  TextColumn get tipo =>
      textEnum<TipoDeInvestimento>().withDefault(const Constant('cdb'))();
  TextColumn get instituicao => text().nullable()();
  TextColumn get indexador =>
      textEnum<Indexador>().withDefault(const Constant('cdi'))();

  /// Centésimos de ponto percentual: 110% do CDI é 11000.
  IntColumn get taxa => integer().nullable()();
  TextColumn get aplicadoEm => text().map(const ConversorDia())();

  /// Quando o dinheiro volta de vez. Vazio nos que não têm prazo.
  TextColumn get vencimento => text().map(const ConversorDia()).nullable()();

  /// Antes dessa data não dá para resgatar (carência).
  TextColumn get carenciaAte => text().map(const ConversorDia()).nullable()();
  BoolColumn get liquidezDiaria =>
      boolean().withDefault(const Constant(false))();

  /// Quanto vale hoje, como informado. Vazio = ainda o que foi aplicado.
  IntColumn get valorAtual => integer().nullable()();
  TextColumn get atualizadoEm => text().map(const ConversorDia()).nullable()();
  TextColumn get observacao => text().withLength(max: 200).nullable()();

  /// Cor do cartão na lista, para distinguir um investimento do outro.
  IntColumn get cor => integer().nullable()();
  IntColumn get pessoaId => integer().nullable().references(
    Pessoas,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

@DataClassName('MovimentoDeInvestimento')
class MovimentosDeInvestimento extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get investimentoId =>
      integer().references(Investimentos, #id, onDelete: KeyAction.cascade)();

  /// Positivo é aporte; negativo é resgate.
  IntColumn get valor => integer()();
  TextColumn get data => text().map(const ConversorDia())();
  IntColumn get contaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

/// Cada vez que a pessoa informa quanto vale o investimento, fica um ponto:
/// é com eles que se desenha a evolução. Um ponto por investimento por dia.
@DataClassName('ValorDeInvestimento')
class ValoresDeInvestimento extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get investimentoId =>
      integer().references(Investimentos, #id, onDelete: KeyAction.cascade)();
  TextColumn get data => text().map(const ConversorDia())();
  IntColumn get valor => integer()();
}

class Reservas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 80)();
  IntColumn get meta => integer().nullable()();
}

@DataClassName('MovimentoDeReserva')
class MovimentosDeReserva extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get reservaId =>
      integer().references(Reservas, #id, onDelete: KeyAction.cascade)();
  IntColumn get valor => integer()();
  TextColumn get data => text().map(const ConversorDia())();

  /// Conta de onde o dinheiro saiu para ser guardado (ou para onde voltou na
  /// retirada). Sem ela a reserva cresce sem que nenhuma conta diminua.
  IntColumn get contaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

@DataClassName('CartaoDeCredito')
class CartoesDeCredito extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 40)();
  IntColumn get fechamento => integer()();
  IntColumn get vencimento => integer()();
  IntColumn get cor => integer().nullable()();

  /// Limite total do cartão, para saber quanto ainda dá para gastar.
  IntColumn get limite => integer().nullable()();

  /// Conta de onde a fatura é debitada.
  IntColumn get contaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get pessoaId => integer().nullable().references(
    Pessoas,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

@DataClassName('ContaBancaria')
class ContasBancarias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 40)();
  TextColumn get banco => text().nullable()();
  TextColumn get agencia => text().nullable()();
  TextColumn get numero => text().nullable()();
  IntColumn get cor => integer().nullable()();
  TextColumn get tipo => text().withDefault(const Constant('corrente'))();
  BoolColumn get empresa => boolean().withDefault(const Constant(false))();
  TextColumn get documento => text().nullable()();
  IntColumn get saldoInicial => integer().nullable()();

  /// A conta que o app sugere quando não há outro palpite: reembolso, reserva,
  /// conta nova a pagar. Só uma conta minha é principal por vez.
  BoolColumn get principal => boolean().withDefault(const Constant(false))();
  IntColumn get pessoaId => integer().nullable().references(
    Pessoas,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

@DataClassName('Categoria')
class Categorias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 40).unique()();
  IntColumn get limiteMensal => integer().nullable()();
  IntColumn get cor => integer().nullable()();
}

class Entradas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get descricao => text().withLength(min: 1, max: 120)();
  IntColumn get valor => integer()();
  TextColumn get data => text().map(const ConversorDia())();
  TextColumn get tipo =>
      textEnum<TipoDeEntrada>().withDefault(const Constant('outro'))();
  BoolColumn get repetir => boolean().withDefault(const Constant(false))();
  TextColumn get ultimaCompetencia => text().nullable()();
  IntColumn get serieId => integer().nullable()();
  TextColumn get frequencia =>
      textEnum<Frequencia>().withDefault(const Constant('mensal'))();
  TextColumn get recebidoEm => text().map(const ConversorDia()).nullable()();
  IntColumn get contaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

class Anexos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get boletoId => integer().nullable().references(
    Boletos,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get cobrancaId => integer().nullable().references(
    Cobrancas,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get tipo => textEnum<TipoDeAnexo>()();
  TextColumn get nome => text().withLength(min: 1, max: 160)();
  BlobColumn get dados => blob()();
}

class ConversorDia extends TypeConverter<DateTime, String> {
  const ConversorDia();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) => dataParaTexto(value);
}

class Pessoas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 80)();
  TextColumn get telefone => text().nullable()();
  TextColumn get chavePix => text().nullable()();
  TextColumn get email => text().nullable()();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  BoolColumn get ehEu => boolean().withDefault(const Constant(false))();
}

class Recorrencias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 120)();
  IntColumn get diaVencimento => integer()();
  IntColumn get valorEstimado => integer().nullable()();
  IntColumn get responsavelId =>
      integer().nullable().references(Pessoas, #id)();
  TextColumn get quemArca => textEnum<QuemArca>()();
  BoolColumn get ativa => boolean().withDefault(const Constant(true))();
  TextColumn get ultimaCompetencia => text()();
  TextColumn get frequencia =>
      textEnum<Frequencia>().withDefault(const Constant('mensal'))();
}

@TableIndex(
  name: 'boleto_por_competencia',
  columns: {#recorrenciaId, #competencia},
  unique: true,
)
@TableIndex(
  name: 'fatura_por_competencia',
  columns: {#cartaoId, #competencia},
  unique: true,
)
class Boletos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get descricao => text().withLength(min: 1, max: 120)();
  IntColumn get valorCentavos => integer().nullable()();
  TextColumn get vencimento => text().map(const ConversorDia())();
  TextColumn get codigoBarras => text().nullable()();
  TextColumn get linhaDigitavel => text().nullable()();
  TextColumn get chavePix => text().withLength(min: 1, max: 512).nullable()();
  IntColumn get responsavelId =>
      integer().nullable().references(Pessoas, #id)();
  TextColumn get quemArca => textEnum<QuemArca>()();
  DateTimeColumn get enviadoEm => dateTime().nullable()();
  TextColumn get pagoEm => text().map(const ConversorDia()).nullable()();
  TextColumn get repasseEm => text().map(const ConversorDia()).nullable()();
  IntColumn get recorrenciaId =>
      integer().nullable().references(Recorrencias, #id)();
  TextColumn get competencia => text().nullable()();
  IntColumn get categoriaId => integer().nullable().references(
    Categorias,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get cartaoId => integer().nullable().references(
    CartoesDeCredito,
    #id,
    onDelete: KeyAction.setNull,
  )();
  BoolColumn get valorDigitado =>
      boolean().withDefault(const Constant(false))();

  /// Quanto saiu de fato da conta. Fica nulo quando é igual ao valor do
  /// boleto; serve para multa, juros, desconto e pagamento parcial.
  IntColumn get valorPago => integer().nullable()();

  /// Mês (AAAA-MM) em que a conta pesa no orçamento, quando não é o do
  /// vencimento: a de janeiro paga em dezembro com o dinheiro de dezembro.
  TextColumn get mesDoOrcamento => text().nullable()();
  IntColumn get contaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

class Grupos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 80)();
  TextColumn get encerradoEm => text().map(const ConversorDia()).nullable()();
}

@DataClassName('MembroDoGrupo')
class MembrosDoGrupo extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get grupoId =>
      integer().references(Grupos, #id, onDelete: KeyAction.cascade)();
  IntColumn get pessoaId => integer().references(Pessoas, #id)();
  IntColumn get cotas => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {grupoId, pessoaId},
  ];
}

class Compras extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get descricao => text().withLength(min: 1, max: 120)();
  TextColumn get dataCompra => text().map(const ConversorDia())();
  IntColumn get valorTotal => integer()();
  IntColumn get qtdParcelas => integer().withDefault(const Constant(1))();
  BoolColumn get mensal => boolean().withDefault(const Constant(false))();
  TextColumn get ultimaCompetencia => text().nullable()();
  IntColumn get categoriaId => integer().nullable().references(
    Categorias,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get grupoId => integer().nullable().references(
    Grupos,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get cartaoId => integer().nullable().references(
    CartoesDeCredito,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get contaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Compra de onde este estorno saiu. Sem chave estrangeira de propósito: a
  /// restauração do backup e a sincronização gravam as compras em qualquer
  /// ordem, e um estorno não deve sumir junto com a compra apagada.
  IntColumn get estornoDeId => integer().nullable()();
}

class Parcelas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get compraId =>
      integer().references(Compras, #id, onDelete: KeyAction.cascade)();
  IntColumn get numero => integer()();
  TextColumn get competencia => text()();
  IntColumn get valor => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {compraId, numero},
  ];
}

class Cobrancas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get parcelaId =>
      integer().references(Parcelas, #id, onDelete: KeyAction.cascade)();
  IntColumn get pessoaId => integer().references(Pessoas, #id)();
  IntColumn get valor => integer()();
  TextColumn get vencimento => text().map(const ConversorDia())();
  DateTimeColumn get enviadaEm => dateTime().nullable()();
}

class Recebimentos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cobrancaId =>
      integer().references(Cobrancas, #id, onDelete: KeyAction.cascade)();
  IntColumn get valor => integer()();
  TextColumn get recebidoEm => text().map(const ConversorDia())();

  /// Conta em que o dinheiro caiu de volta.
  IntColumn get contaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

/// Dinheiro que anda entre contas minhas. Não é gasto nem entrada: só muda
/// de lugar, e sem registrar isso o saldo das contas vira ficção no primeiro
/// resgate da poupança.
@DataClassName('TransferenciaDeConta')
class Transferencias extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deContaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get paraContaId => integer().nullable().references(
    ContasBancarias,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get valor => integer()();
  TextColumn get data => text().map(const ConversorDia())();
  TextColumn get observacao => text().withLength(max: 120).nullable()();
}

@DataClassName('ChavePix')
class ChavesPix extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get apelido => text().withLength(min: 1, max: 40)();
  TextColumn get tipo => text()();
  TextColumn get chave => text().withLength(min: 1, max: 140)();
  BoolColumn get padrao => boolean().withDefault(const Constant(false))();
  TextColumn get titular => text().nullable()();
  TextColumn get cidade => text().nullable()();
}

@DataClassName('PagamentoDeGrupo')
class PagamentosDeGrupo extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get grupoId =>
      integer().references(Grupos, #id, onDelete: KeyAction.cascade)();
  IntColumn get pagadorId => integer().references(Pessoas, #id)();
  TextColumn get descricao => text().withLength(min: 1, max: 120)();
  IntColumn get valor => integer()();
  TextColumn get data => text().map(const ConversorDia())();
}

@DataClassName('ParteDePagamento')
class PartesDePagamento extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get pagamentoId => integer().references(
    PagamentosDeGrupo,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get pessoaId => integer().references(Pessoas, #id)();
  IntColumn get valor => integer()();
}

class FilaDeEnvio extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tabela => text()();
  IntColumn get linhaId => integer()();
}
