import 'package:avia/dados/banco.dart';
import 'package:avia/dominio/comprometido.dart';
import 'package:avia/dominio/estratificacao.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final compra = Compra(
    id: 1,
    descricao: 'Geladeira',
    dataCompra: DateTime(2027, 3, 2),
    valorTotal: 30000,
    qtdParcelas: 3,
    mensal: false,
    cartaoId: 1,
  );
  Parcela parcela(int numero, String competencia) => Parcela(
    id: numero,
    compraId: 1,
    numero: numero,
    competencia: competencia,
    valor: 10000,
  );
  final parcelas = [
    for (final (n, c) in [(1, '2027-03'), (2, '2027-04'), (3, '2027-05')])
      ParcelaDoCartao(compra: compra, parcela: parcela(n, c)),
  ];

  test('a fatura do mês não conta, as próximas sim', () {
    final futuro = comprometidoNoCartao(parcelas: parcelas, atual: '2027-03');
    expect(futuro.total, 20000);
    expect(futuro.meses, 2);
    expect(futuro.minhaParte, 20000);
  });

  test('o que é cobrado de outra pessoa sai da minha parte', () {
    final ana = Pessoa(id: 9, nome: 'Ana', ativo: true, ehEu: false);
    final cobrancas = [
      for (final item in parcelas.skip(1))
        CobrancaDetalhada(
          cobranca: Cobranca(
            id: item.parcela.id,
            parcelaId: item.parcela.id,
            pessoaId: ana.id,
            valor: 4000,
            vencimento: DateTime(2027, 4, 12),
          ),
          parcela: item.parcela,
          compra: compra,
          pessoa: ana,
          recebido: 0,
        ),
    ];
    final futuro = comprometidoNoCartao(
      parcelas: parcelas,
      atual: '2027-03',
      cobrancas: cobrancas,
    );
    expect(futuro.total, 20000);
    expect(futuro.minhaParte, 12000);
  });

  test('cartão sem parcela futura não tem compromisso', () {
    final futuro = comprometidoNoCartao(parcelas: parcelas, atual: '2027-05');
    expect(futuro.vazio, isTrue);
    expect(futuro.meses, 0);
  });
  test('o limite conta as parcelas de fatura que ainda não foi paga', () {
    final limite = limiteDoCartao(
      limite: 100000,
      parcelas: parcelas,
      atual: '2027-03',
      competenciasPagas: const {},
    );
    // As três parcelas pesam, inclusive as dos meses que vêm.
    expect(limite.usado, 30000);
    expect(limite.disponivel, 70000);
    expect(limite.estourou, isFalse);
  });

  test('fatura paga devolve o limite', () {
    final limite = limiteDoCartao(
      limite: 100000,
      parcelas: parcelas,
      atual: '2027-03',
      competenciasPagas: const {'2027-03'},
    );
    expect(limite.usado, 20000);
    expect(limite.disponivel, 80000);
  });

  test('passar do limite aparece como estourado', () {
    final limite = limiteDoCartao(
      limite: 25000,
      parcelas: parcelas,
      atual: '2027-03',
      competenciasPagas: const {},
    );
    expect(limite.estourou, isTrue);
    expect(limite.disponivel, -5000);
    expect(limite.proporcao, greaterThan(1));
  });
  test('parcela de mês passado sem fatura não pesa no limite', () {
    // Compra de fevereiro lançada em março: não existe fatura de fevereiro,
    // então não há como dizer que está em aberto.
    final limite = limiteDoCartao(
      limite: 100000,
      parcelas: parcelas,
      atual: '2027-04',
      competenciasPagas: const {},
    );
    // Só as de abril em diante: 2027-04 e 2027-05.
    expect(limite.usado, 20000);
    expect(limite.disponivel, 80000);
  });

  test('fatura passada ainda em aberto continua pesando', () {
    final limite = limiteDoCartao(
      limite: 100000,
      parcelas: parcelas,
      atual: '2027-04',
      competenciasPagas: const {},
      competenciasEmAberto: const {'2027-03'},
    );
    // Março está atrasada e aberta, então pesa junto com abril e maio.
    expect(limite.usado, 30000);
  });

  test('fatura passada paga não pesa mesmo que esteja na lista', () {
    final limite = limiteDoCartao(
      limite: 100000,
      parcelas: parcelas,
      atual: '2027-04',
      competenciasPagas: const {'2027-03'},
      competenciasEmAberto: const {'2027-03'},
    );
    expect(limite.usado, 20000);
  });
}
