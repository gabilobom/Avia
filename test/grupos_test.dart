import 'package:avia/app/mes.dart';
import 'package:avia/dados/banco.dart';
import 'package:avia/dados/repositorio.dart';
import 'package:avia/dominio/mensagens.dart';
import 'package:avia/dominio/rateio.dart';
import 'package:avia/dominio/resumo.dart';
import 'package:avia/servicos/backup.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rateia 8 pessoas com quem paga por 3 e por 2', () {
    final partes = ratearPorCotas(
      total: 80000,
      minhaId: 1,
      cotas: const [
        Cota(pessoaId: 1, pessoas: 2),
        Cota(pessoaId: 2, pessoas: 3),
        Cota(pessoaId: 3, pessoas: 1),
        Cota(pessoaId: 4, pessoas: 1),
        Cota(pessoaId: 5, pessoas: 1),
      ],
    );

    expect({for (final p in partes) p.pessoaId: p.valor}, {
      1: 20000,
      2: 30000,
      3: 10000,
      4: 10000,
      5: 10000,
    });
  });

  test('o rateio sempre fecha e os centavos não caem em mim', () {
    for (final total in [1, 7, 100, 10001]) {
      final partes = ratearPorCotas(
        total: total,
        minhaId: 1,
        cotas: const [
          Cota(pessoaId: 1, pessoas: 2),
          Cota(pessoaId: 2, pessoas: 3),
          Cota(pessoaId: 3, pessoas: 3),
        ],
      );
      expect(partes.fold(0, (s, p) => s + p.valor), total);
      expect(
        partes.singleWhere((p) => p.pessoaId == 1).valor,
        lessThanOrEqualTo((total * 2 + 7) ~/ 8),
      );
    }
  });

  test('cria o gasto do grupo já com as cobranças e guarda no backup', () async {
    final banco = Banco(NativeDatabase.memory());
    final repositorio = Repositorio(banco);
    final dia = DateTime(2027, 1, 10);
    await repositorio.salvarPessoa(nome: 'Alixandre');
    await repositorio.salvarPessoa(nome: 'Bia');
    final pessoas = await banco.select(banco.pessoas).get();
    final cotas = [
      Cota(pessoaId: pessoas[0].id, pessoas: 2),
      Cota(pessoaId: pessoas[1].id, pessoas: 3),
      Cota(pessoaId: pessoas[2].id, pessoas: 1),
    ];
    final grupo = await repositorio.salvarGrupo(nome: 'Jeri', membros: cotas);
    await repositorio.criarCompra(
      DadosCompra(
        descricao: 'Pousada',
        valorTotal: 60000,
        quantidade: 1,
        dataCompra: dia,
        primeiroVencimento: dia,
        grupoId: grupo,
        partes: ratearPorCotas(
          total: 60000,
          cotas: cotas,
          minhaId: pessoas[0].id,
        ).where((p) => p.pessoaId != pessoas[0].id).toList(),
      ),
    );

    final itens = await repositorio.observarCobrancas().first;
    expect(itens.map((c) => c.cobranca.valor).toSet(), {30000, 10000});
    expect(itens.first.parcela.valor, 60000);
    expect(
      mensagemDoGrupo(nome: 'Bia', grupo: 'Jeri', itens: [itens.last]),
      contains('sua parte de Jeri'),
    );

    await repositorio.removerPessoa(pessoas[2].id);
    expect(await banco.select(banco.membrosDeGrupo).get(), hasLength(3));

    final copia = await gerarBackup(banco, dia);
    final outro = Banco(NativeDatabase.memory());
    await restaurarBackup(
      outro,
      lerBackup(copia, versaoAtual: outro.schemaVersion),
    );
    expect(await gerarBackup(outro, dia), copia);

    await repositorio.excluirGrupo(grupo);
    expect(await banco.select(banco.membrosDeGrupo).get(), isEmpty);
    expect((await banco.select(banco.compras).getSingle()).grupoId, isNull);
    expect(await banco.select(banco.cobrancas).get(), hasLength(2));
    await outro.close();
    await banco.close();
  });

  test('o mês atual mostra atrasadas e os outros só o próprio mês', () {
    final hoje = DateTime(2027, 1, 10);
    bool aparece(DateTime vencimento, DateTime mes, {bool quitado = false}) =>
        apareceNoMes(
          vencimento: vencimento,
          quitado: quitado,
          mes: mes,
          hoje: hoje,
        );

    expect(aparece(DateTime(2026, 12, 5), DateTime(2027, 1)), isTrue);
    expect(
      aparece(DateTime(2026, 12, 5), DateTime(2027, 1), quitado: true),
      isFalse,
    );
    expect(aparece(DateTime(2027, 2, 5), DateTime(2027, 1)), isFalse);
    expect(aparece(DateTime(2026, 12, 5), DateTime(2027, 2)), isFalse);
    expect(aparece(DateTime(2027, 2, 5), DateTime(2027, 2)), isTrue);
    expect(montarResumo(boletos: [], cobrancas: [], hoje: hoje).totalDoMes, 0);
  });
}
