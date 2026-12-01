import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import '../dados/banco.dart';

const tabelasSincronizadas = [
  'categorias',
  'cartoes_de_credito',
  'pessoas',
  'chaves_pix',
  'recorrencias',
  'boletos',
  'grupos',
  'membros_do_grupo',
  'compras',
  'parcelas',
  'cobrancas',
  'recebimentos',
  'entradas',
  'reservas',
  'movimentos_de_reserva',
  'pagamentos_de_grupo',
  'partes_de_pagamento',
];

const gravacoesGratuitasPorDia = 20000;
const limiteDiarioDeGravacoes = 14000;
const espacoGratuito = 1024 * 1024 * 1024;
const _loteMaximo = 400;
const _esperaDoServidor = Duration(seconds: 20);

Future<void> criarGatilhosDaNuvem(Banco banco) async {
  for (final tabela in tabelasSincronizadas) {
    for (final (evento, linha) in const [
      ('INSERT', 'NEW'),
      ('UPDATE', 'NEW'),
      ('DELETE', 'OLD'),
    ]) {
      await banco.customStatement(
        'CREATE TRIGGER IF NOT EXISTS nuvem_${tabela}_${evento.toLowerCase()} '
        'AFTER $evento ON "$tabela" BEGIN '
        'INSERT INTO fila_de_envio (tabela, linha_id) '
        "VALUES ('$tabela', $linha.id); END",
      );
    }
  }
}

class OperacaoRemota {
  const OperacaoRemota(this.tabela, this.id, this.dados);

  final String tabela;
  final int id;
  final Map<String, Object?>? dados;
}

abstract interface class ArmazemRemoto {
  Future<void> gravar(List<OperacaoRemota> operacoes);

  Future<Map<String, List<Map<String, Object?>>>> baixarTudo();
}

class ArmazemFirestore implements ArmazemRemoto {
  ArmazemFirestore(this.usuarioId);

  final String usuarioId;

  CollectionReference<Map<String, dynamic>> _colecao(String tabela) =>
      FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuarioId)
          .collection(tabela);

  @override
  Future<void> gravar(List<OperacaoRemota> operacoes) async {
    final lote = FirebaseFirestore.instance.batch();
    for (final operacao in operacoes) {
      final documento = _colecao(operacao.tabela).doc('${operacao.id}');
      final dados = operacao.dados;
      if (dados == null) {
        lote.delete(documento);
      } else {
        lote.set(documento, dados);
      }
    }
    try {
      await lote.commit().timeout(_esperaDoServidor);
    } on TimeoutException {
      return;
    }
  }

  @override
  Future<Map<String, List<Map<String, Object?>>>> baixarTudo() async => {
    for (final tabela in tabelasSincronizadas)
      tabela: [
        for (final documento in (await _colecao(
          tabela,
        ).get(const GetOptions(source: Source.server))).docs)
          documento.data(),
      ],
  };
}

class Sincronizador {
  Sincronizador(this.banco, this.remoto);

  final Banco banco;
  final ArmazemRemoto remoto;

  Future<int> pendentes() async => (await banco
      .customSelect(
        'SELECT COUNT(*) AS total FROM '
        '(SELECT DISTINCT tabela, linha_id FROM fila_de_envio)',
        readsFrom: {banco.filaDeEnvio},
      )
      .map((linha) => linha.read<int>('total'))
      .getSingle());

  Future<void> enfileirarTudo() => banco.transaction(() async {
    for (final tabela in tabelasSincronizadas) {
      await banco.customStatement(
        'INSERT INTO fila_de_envio (tabela, linha_id) '
        "SELECT '$tabela', id FROM \"$tabela\"",
      );
    }
  });

  Future<int> enviar({required int limite}) async {
    var enviadas = 0;
    while (enviadas < limite) {
      final tamanho = limite - enviadas < _loteMaximo
          ? limite - enviadas
          : _loteMaximo;
      final fila = await banco
          .customSelect(
            'SELECT tabela, linha_id, MAX(id) AS ultimo FROM fila_de_envio '
            'GROUP BY tabela, linha_id ORDER BY ultimo LIMIT ?',
            variables: [Variable.withInt(tamanho)],
          )
          .get();
      if (fila.isEmpty) break;
      final operacoes = <OperacaoRemota>[];
      for (final item in fila) {
        final tabela = item.read<String>('tabela');
        final id = item.read<int>('linha_id');
        final atual = await banco
            .customSelect(
              'SELECT * FROM "$tabela" WHERE id = ?',
              variables: [Variable.withInt(id)],
            )
            .getSingleOrNull();
        operacoes.add(OperacaoRemota(tabela, id, atual?.data));
      }
      await remoto.gravar(operacoes);
      await banco.transaction(() async {
        for (final item in fila) {
          await banco.customStatement(
            'DELETE FROM fila_de_envio '
            'WHERE tabela = ? AND linha_id = ? AND id <= ?',
            [
              item.read<String>('tabela'),
              item.read<int>('linha_id'),
              item.read<int>('ultimo'),
            ],
          );
        }
      });
      enviadas += operacoes.length;
    }
    return enviadas;
  }

  Future<bool> aparelhoVazio() async {
    for (final tabela in const ['boletos', 'compras', 'entradas', 'grupos']) {
      final total = await banco
          .customSelect('SELECT COUNT(*) AS total FROM "$tabela"')
          .map((linha) => linha.read<int>('total'))
          .getSingle();
      if (total > 0) return false;
    }
    return true;
  }

  Future<int> restaurar() async {
    final dados = await remoto.baixarTudo();
    final total = dados.values.fold(0, (soma, linhas) => soma + linhas.length);
    if (total == 0) return 0;
    await banco.transaction(() async {
      for (final tabela in tabelasSincronizadas.reversed) {
        await banco.customStatement('DELETE FROM "$tabela"');
      }
      for (final tabela in tabelasSincronizadas) {
        for (final linha in dados[tabela] ?? const <Map<String, Object?>>[]) {
          final colunas = linha.keys.toList();
          await banco.customInsert(
            'INSERT INTO "$tabela" (${colunas.map((c) => '"$c"').join(', ')}) '
            'VALUES (${List.filled(colunas.length, '?').join(', ')})',
            variables: [for (final c in colunas) Variable(linha[c])],
          );
        }
      }
      await banco.customStatement('DELETE FROM fila_de_envio');
    });
    return total;
  }

  Future<int> tamanhoEstimado() async {
    var bytes = 0;
    for (final tabela in tabelasSincronizadas) {
      for (final linha
          in await banco.customSelect('SELECT * FROM "$tabela"').get()) {
        bytes += utf8.encode(jsonEncode(linha.data)).length + 64;
      }
    }
    return bytes;
  }
}
