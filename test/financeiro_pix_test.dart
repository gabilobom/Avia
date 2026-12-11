import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/financeiro.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/dominio/pix.dart';
import 'package:avia/servicos/backup.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calcula o CRC16 do padrão CCITT', () {
    expect(crc16('123456789'), '29B1');
  });

  test('monta o Pix Copia e Cola com tamanho e verificador corretos', () {
    final codigo = pixCopiaECola(
      tipo: 'Telefone',
      chave: '(85) 99999-0000',
      titular: 'José da Conceição Araújo Albuquerque',
      cidade: 'São Gonçalo do Amarante',
      centavos: 20795,
    )!;

    expect(codigo, startsWith('000201'));
    expect(codigo, contains('0014br.gov.bcb.pix0114+5585999990000'));
    expect(codigo, contains('5406207.95'));
    expect(codigo, contains('5924JOSE DA CONCEICAO ARAUJO'));
    expect(codigo, contains('6014SAO GONCALO DO'));
    expect(
      crc16(codigo.substring(0, codigo.length - 4)),
      codigo.substring(codigo.length - 4),
    );
    expect(
      pixCopiaECola(
        tipo: 'E-mail',
        chave: 'a@b.com',
        titular: '',
        cidade: 'Fortaleza',
        centavos: 100,
      ),
      isNull,
    );
    expect(chaveNoFormatoPix('CPF', '123.456.789-09'), '12345678909');
  });

  test('separa o que é meu, o reembolsável e protege o CSV', () async {
    final banco = Banco(NativeDatabase.memory());
    final repositorio = Repositorio(banco);
    final mes = DateTime(2027, 1, 10);
    await repositorio.salvarPessoa(nome: 'Ana');
    final ana = (await banco.select(banco.pessoas).get()).last.id;
    final casa = await repositorio.criarCategoria('Casa');
    expect(await repositorio.criarCategoria('casa'), casa);
    for (final (nome, valor, quem) in [
      ('=SOMA(A1)', 10000, QuemArca.eu),
      ('Da família', 5000, QuemArca.familia),
    ]) {
      await repositorio.salvarBoleto(
        BoletosCompanion.insert(
          descricao: nome,
          valorCentavos: Value(valor),
          vencimento: mes,
          quemArca: quem,
          categoriaId: Value(casa),
        ),
      );
    }
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Mercado',
        valorTotal: 9000,
        quantidade: 1,
        dataCompra: mes,
        primeiroVencimento: mes,
        partes: [Parte(pessoaId: ana, valor: 6000)],
      ),
    );
    final cobranca = (await banco.select(banco.cobrancas).get()).single;
    await repositorio.receberParte(cobranca.id, 1000, mes);
    await expectLater(
      repositorio.receberParte(cobranca.id, 5001, mes),
      throwsA(isA<AlteracaoNaoPermitida>()),
    );
    await repositorio.salvarEntrada(
      descricao: 'Salário',
      valor: 30000,
      data: mes,
    );
    await repositorio.anexar(
      cobrancaId: cobranca.id,
      tipo: TipoDeAnexo.comprovante,
      nome: 'recibo.pdf',
      dados: Uint8List.fromList([1, 2, 3, 250]),
    );

    final dados = DadosFinanceiros(
      boletos: await repositorio.observarBoletos().first,
      cobrancas: await repositorio.observarCobrancas().first,
      parcelas: await repositorio.observarParcelas().first,
      recebimentos: await repositorio.observarRecebimentos().first,
      entradas: await repositorio.observarEntradas().first,
      categorias: await repositorio.observarCategorias().first,
    );
    final financas = financasDoMes(dados, mes);

    expect(financas.meusBoletos, 10000);
    expect(financas.boletosDaFamilia, 5000);
    // Compra sem cartão não é fatura: entra como rateio.
    expect(financas.fatura, 0);
    expect(financas.minhaParteNoCartao, 0);
    expect(financas.comprasSemCartao, 9000);
    expect(financas.reembolsavel, 6000);
    expect(financas.minhaParteNosRateios, 3000);
    expect(financas.aReceber, 5000);
    expect(financas.recebidoNoMes, 1000);
    expect(financas.saldoPrevisto, 17000);
    expect(financas.porCategoria, {'Casa': 10000, semCategoria: 3000});
    expect(csvDoMes(dados, mes), contains('"\'=SOMA(A1)"'));

    final copia = await gerarBackup(banco, mes);
    final outro = Banco(NativeDatabase.memory());
    await restaurarBackup(
      outro,
      lerBackup(copia, versaoAtual: outro.schemaVersion),
    );
    expect((await outro.select(outro.anexos).getSingle()).dados, [
      1,
      2,
      3,
      250,
    ]);
    expect(await gerarBackup(outro, mes), copia);

    await repositorio.excluirCategoria(casa);
    expect((await banco.select(banco.boletos).get()).first.categoriaId, isNull);
    await outro.close();
    await banco.close();
  });
}
