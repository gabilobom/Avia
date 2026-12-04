import 'package:avia/dados/banco.dart';
import 'package:avia/dominio/mensagens.dart';
import 'package:avia/dominio/modelos.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:flutter_test/flutter_test.dart';

CobrancaDetalhada cobranca({
  required int id,
  required DateTime vencimento,
  int valor = 18000,
  int recebido = 0,
  int parcelas = 10,
}) => CobrancaDetalhada(
  cobranca: Cobranca(
    id: id,
    parcelaId: id,
    pessoaId: 2,
    valor: valor,
    vencimento: vencimento,
  ),
  parcela: Parcela(
    id: id,
    compraId: 1,
    numero: 3,
    competencia: '2026-12',
    valor: valor,
  ),
  compra: Compra(
    id: 1,
    descricao: 'Geladeira',
    dataCompra: vencimento,
    valorTotal: valor * parcelas,
    qtdParcelas: parcelas,
    mensal: false,
  ),
  pessoa: const Pessoa(id: 2, nome: 'Ana', ativo: true, ehEu: false),
  recebido: recebido,
);

String semEspacoFixo(String texto) => texto.replaceAll(' ', ' ');

void main() {
  test('as parcelas e as partes sempre fecham com o total', () {
    for (final total in [1, 100, 1001, 59999]) {
      for (final quantidade in [1, 3, 7, 12]) {
        final metade = total ~/ 2;
        final partes = [
          if (metade > 0) Parte(pessoaId: 1, valor: metade),
          if (total - metade - total ~/ 5 > 0)
            Parte(pessoaId: 2, valor: total - metade - total ~/ 5),
        ];
        final plano = planejarParcelas(
          total: total,
          quantidade: quantidade,
          primeiroVencimento: DateTime(2026, 12, 5),
          partes: partes,
        );

        expect(plano.fold(0, (s, p) => s + p.valor), total);
        for (final parcela in plano) {
          expect(
            parcela.partes.fold(0, (s, p) => s + p.valor),
            lessThanOrEqualTo(parcela.valor),
          );
        }
        for (final parte in partes) {
          final somada = plano
              .expand((p) => p.partes)
              .where((p) => p.pessoaId == parte.pessoaId)
              .fold(0, (s, p) => s + p.valor);
          expect(somada, parte.valor);
        }
      }
    }
  });

  test('os centavos que sobram vão para as primeiras parcelas', () {
    expect(dividirEmPartes(100, 3), [34, 33, 33]);
  });

  test('vencimento no fim do mês usa o último dia sem se deslocar', () {
    final inicio = DateTime(2027, 1, 31);

    expect(mesesDepois(inicio, 1), DateTime(2027, 2, 28));
    expect(mesesDepois(inicio, 2), DateTime(2027, 3, 31));
    expect(mesesDepois(inicio, 12), DateTime(2028, 1, 31));
  });

  test('recusa divisão maior que a compra', () {
    expect(
      () => planejarParcelas(
        total: 100,
        quantidade: 1,
        primeiroVencimento: DateTime(2026, 12, 5),
        partes: const [Parte(pessoaId: 1, valor: 101)],
      ),
      throwsArgumentError,
    );
  });

  test('cobrança do mês junta atrasadas e ignora futuras e recebidas', () {
    final itens = cobrancasDoMes(
      [
        cobranca(id: 1, vencimento: DateTime(2026, 12, 5)),
        cobranca(id: 2, vencimento: DateTime(2026, 11, 5), recebido: 8000),
        cobranca(id: 3, vencimento: DateTime(2027, 1, 5)),
        cobranca(id: 4, vencimento: DateTime(2026, 12, 5), recebido: 18000),
      ],
      pessoaId: 2,
      mes: DateTime(2026, 12, 20),
    );

    expect(itens.map((c) => c.cobranca.id), [2, 1]);
    final mensagem = semEspacoFixo(
      mensagemDeCobranca(nome: 'Ana', mes: DateTime(2026, 12), itens: itens),
    );
    expect(mensagem, contains('em dezembro'));
    expect(
      mensagem,
      contains('• Geladeira (3/10): R\$ 100,00 (vence 05/11/2026)'),
    );
    expect(mensagem, contains('Total: R\$ 280,00'));
  });

  test('resumo da cobrança leva a chave Pix, se houver', () {
    final itens = [cobranca(id: 1, vencimento: DateTime(2026, 12, 5))];
    final com = semEspacoFixo(
      mensagemDeCobranca(
        nome: 'Ana',
        mes: DateTime(2026, 12),
        itens: itens,
        chavePix: 'gabi@pix.com',
      ),
    );
    final sem = mensagemDeCobranca(
      nome: 'Ana',
      mes: DateTime(2026, 12),
      itens: itens,
    );
    expect(com, contains('Pix: gabi@pix.com'));
    expect(sem, isNot(contains('Pix:')));
    expect(
      mensagemDoGrupo(
        nome: 'Ana',
        grupo: 'Viagem',
        itens: itens,
        chavePix: 'gabi@pix.com',
      ),
      contains('Pix: gabi@pix.com'),
    );
  });

  test('resumo do boleto leva o código de barras ou o Pix', () {
    BoletoDetalhado boleto({String? codigo, String? pix}) => BoletoDetalhado(
      boleto: Boleto(
        id: 1,
        descricao: 'Água',
        vencimento: DateTime(2026, 12, 5),
        quemArca: QuemArca.familia,
        valorCentavos: 9000,
        linhaDigitavel: codigo,
        chavePix: pix,
        valorDigitado: false,
      ),
    );

    final comCodigo = mensagemDoBoleto(boleto(codigo: '34191.79001 01043'));
    expect(comCodigo, contains('Código de barras: 34191.79001 01043'));
    expect(comCodigo, contains('Segue boleto'));
    final comPix = mensagemDoBoleto(boleto(pix: 'agua@pix.com'));
    expect(comPix, contains('Pix: agua@pix.com'));
    expect(comPix, contains('por Pix'));
    expect(mensagemDoBoleto(boleto()), isNot(contains('Pix:')));
  });

  test('monta o link do WhatsApp sem trocar espaço por sinal de mais', () {
    final link = linkDoWhatsApp(
      'Oi, Ana!\nValor: R\$ 1,00 & +',
      telefone: '85999990000',
    );

    expect(link.path, '/5585999990000');
    expect(link.toString(), isNot(contains('+')));
    expect(link.queryParameters['text'], 'Oi, Ana!\nValor: R\$ 1,00 & +');
    expect(linkDoWhatsApp('x').toString(), 'https://wa.me/?text=x');
  });
}
