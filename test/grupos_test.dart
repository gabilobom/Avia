import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/mensagens.dart';
import 'package:avia/dominio/parcelamento.dart';
import 'package:avia/dominio/periodo.dart';
import 'package:avia/dominio/rateio.dart';
import 'package:avia/servicos/backup.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rateia 8 pessoas com quem paga por 3 e por 2', () {
    expect(dividirPorCotas(80000, [3, 1, 1, 1, 2]), [
      30000,
      10000,
      10000,
      10000,
      20000,
    ]);
  });

  test('o rateio sempre fecha e os centavos não caem no último', () {
    for (final total in [1, 7, 100, 10001]) {
      final partes = dividirPorCotas(total, [3, 3, 2]);
      expect(partes.fold(0, (a, b) => a + b), total);
      expect(partes.every((p) => p >= 0), isTrue);
      expect(partes.last, lessThanOrEqualTo(total * 2 ~/ 8));
    }
    expect(dividirPorCotas(100, []), isEmpty);
  });

  test('cria o gasto do grupo com as cobranças e guarda no backup', () async {
    final banco = Banco(NativeDatabase.memory());
    final repositorio = Repositorio(banco);
    final dia = DateTime(2027, 1, 10);
    await repositorio.salvarPessoa(nome: 'Alixandre');
    await repositorio.salvarPessoa(nome: 'Bia');
    final pessoas = await banco.select(banco.pessoas).get();
    final eu = pessoas[0].id;
    final alixandre = pessoas[1].id;
    final bia = pessoas[2].id;
    final grupo = await repositorio.salvarGrupo(
      nome: 'Jeri',
      cotasPorPessoa: {eu: 2, alixandre: 3, bia: 1},
    );
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Pousada',
        valorTotal: 60000,
        quantidade: 1,
        dataCompra: dia,
        primeiroVencimento: dia,
        grupoId: grupo,
        partes: [
          Parte(pessoaId: alixandre, valor: 30000),
          Parte(pessoaId: bia, valor: 10000),
        ],
      ),
    );

    final itens = await repositorio.observarCobrancas().first;
    expect(itens.map((c) => c.cobranca.valor).toSet(), {30000, 10000});
    expect(itens.first.parcela.valor, 60000);
    expect(itens.first.compra.grupoId, grupo);
    expect(
      mensagemDoGrupo(nome: 'Bia', grupo: 'Jeri', itens: [itens.last]),
      contains('sua parte de Jeri'),
    );
    final salvo = (await repositorio.observarGrupos().first).single;
    expect(salvo.totalDePessoas, 6);
    expect(salvo.membros.first.pessoa.ehEu, isTrue);

    await repositorio.removerPessoa(bia);
    expect(await banco.select(banco.membrosDoGrupo).get(), hasLength(3));

    final copia = await gerarBackup(banco, dia);
    final outro = Banco(NativeDatabase.memory());
    await restaurarBackup(
      outro,
      lerBackup(copia, versaoAtual: outro.schemaVersion),
    );
    expect(await gerarBackup(outro, dia), copia);

    final antigo = copia
        .replaceFirst('"versao":${banco.schemaVersion}', '"versao":4')
        .replaceFirst(RegExp(r'"grupos":\[[^\]]*\],'), '')
        .replaceFirst(RegExp(r'"membrosDoGrupo":\[[^\]]*\],'), '')
        .replaceAll(RegExp(r',"grupoId":\d+'), '');
    expect(lerBackup(antigo, versaoAtual: 10).grupos, isEmpty);

    await repositorio.excluirGrupo(grupo);
    expect(await banco.select(banco.membrosDoGrupo).get(), isEmpty);
    expect((await banco.select(banco.compras).getSingle()).grupoId, isNull);
    expect(await banco.select(banco.cobrancas).get(), hasLength(2));
    await outro.close();
    await banco.close();
  });

  test('o mês atual mostra atrasadas e os outros só o próprio mês', () {
    final hoje = DateTime(2027, 1, 10);
    bool aparece(DateTime vencimento, DateTime mes, {bool quitado = false}) =>
        noPeriodo(vencimento, quitado: quitado, mes: mes, hoje: hoje);

    expect(aparece(DateTime(2026, 12, 5), DateTime(2027, 1)), isTrue);
    expect(
      aparece(DateTime(2026, 12, 5), DateTime(2027, 1), quitado: true),
      isFalse,
    );
    expect(aparece(DateTime(2027, 2, 5), DateTime(2027, 1)), isFalse);
    expect(aparece(DateTime(2026, 12, 5), DateTime(2027, 2)), isFalse);
    expect(aparece(DateTime(2027, 2, 5), DateTime(2027, 2)), isTrue);
  });
}
