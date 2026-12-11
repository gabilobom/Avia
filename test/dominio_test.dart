import 'package:avia/core/datas.dart';
import 'package:avia/core/dinheiro.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/resumo.dart';
import 'package:avia/dominio/situacao.dart';
import 'package:flutter_test/flutter_test.dart';

BoletoDetalhado boleto({
  required DateTime vencimento,
  int? valor = 1000,
  String? linha,
  DateTime? pagoEm,
}) => BoletoDetalhado(
  boleto: Boleto(
    id: 1,
    valorDigitado: false,
    descricao: 'Luz',
    valorCentavos: valor,
    vencimento: vencimento,
    linhaDigitavel: linha,
    quemArca: QuemArca.eu,
    pagoEm: pagoEm,
  ),
);

void main() {
  test('A pagar conta só o que sai do meu dinheiro', () {
    final daFamilia = BoletoDetalhado(
      boleto: Boleto(
        id: 2,
        valorDigitado: false,
        descricao: 'Enel',
        valorCentavos: 5000,
        vencimento: DateTime(2026, 12, 20),
        quemArca: QuemArca.familia,
      ),
    );
    final meu = boleto(vencimento: DateTime(2026, 12, 20), valor: 2000);
    final resumo = montarResumo(
      hoje: DateTime(2026, 12, 11),
      cobrancas: const [],
      boletos: [daFamilia, meu],
      mes: DateTime(2026, 12),
    );
    expect(resumo.totalDoMes, 2000);
    expect(resumo.totalBoletos, 2000);
  });

  final hoje = DateTime(2026, 11, 30);

  test('lê valores em reais como centavos', () {
    expect(lerCentavos('119,90'), 11990);
    expect(lerCentavos('R\$ 1.234,5'), 123450);
    expect(lerCentavos('1.234'), 123400);
    expect(lerCentavos('12.50'), 1250);
    expect(lerCentavos('7'), 700);
    expect(lerCentavos('0,29'), 29);
    expect(lerCentavos(''), isNull);
    expect(lerCentavos('abc'), isNull);
    expect(lerCentavos('1,234'), isNull);
    expect(lerCentavos('-5'), isNull);
  });

  test('calcula a situação do boleto', () {
    expect(
      situacaoDoBoleto(boleto(vencimento: hoje)),
      SituacaoBoleto.faltaCodigo,
    );
    expect(
      situacaoDoBoleto(boleto(vencimento: hoje, linha: '1')),
      SituacaoBoleto.naoConferido,
    );
    expect(
      situacaoDoBoleto(
        boleto(
          vencimento: hoje,
          linha: '00190500954014481606906809350314337370000000100',
        ),
      ),
      SituacaoBoleto.pronta,
    );
    expect(
      situacaoDoBoleto(boleto(vencimento: hoje, pagoEm: hoje)),
      SituacaoBoleto.paga,
    );
  });

  test('separa as pendências sem repetir e ignora as pagas', () {
    final boletos = [
      boleto(vencimento: DateTime(2026, 11, 29)),
      boleto(vencimento: hoje, linha: '1'),
      boleto(vencimento: DateTime(2026, 12, 7)),
      boleto(vencimento: DateTime(2026, 12, 8), valor: null),
      boleto(vencimento: DateTime(2026, 12, 20), linha: '1'),
      boleto(vencimento: hoje, pagoEm: hoje, valor: 99999),
    ];
    final resumo = montarResumo(
      hoje: hoje,
      cobrancas: const [],
      boletos: boletos,
    );
    final dezembro = montarResumo(
      hoje: hoje,
      cobrancas: const [],
      boletos: boletos,
      mes: DateTime(2026, 12),
    );

    expect(resumo.vencidas.boletos, hasLength(1));
    expect(resumo.hoje.boletos, hasLength(1));
    expect(resumo.proximas.boletos, hasLength(1));
    expect(resumo.semCodigo, hasLength(1));
    expect(resumo.totalBoletos, 4000);
    expect(resumo.totalDoMes, 2000);
    expect(resumo.atrasadas, 1);
    expect(resumo.boletosSemValor, 0);
    expect(dezembro.boletosSemValor, 1);
    expect(dezembro.totalDoMes, 2000);
  });

  test('a receber no mês soma as entradas que ainda vão cair', () {
    Entrada entrada(DateTime data, int valor, {bool recebida = false}) =>
        Entrada(
          id: data.day,
          descricao: 'Salário',
          valor: valor,
          data: data,
          tipo: TipoDeEntrada.salario,
          repetir: false,
          frequencia: Frequencia.mensal,
          recebidoEm: recebida ? data : null,
        );
    final resumo = montarResumo(
      hoje: hoje,
      boletos: const [],
      cobrancas: const [],
      entradas: [
        entrada(somarDias(hoje, -1), 100000, recebida: true),
        entrada(hoje, 500000),
        entrada(DateTime(hoje.year, hoje.month + 1, 5), 700000),
      ],
    );
    expect(resumo.entradasNoMes, 500000);
    expect(resumo.aReceberNoMes, 500000);
  });
}
