import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import '../dados/banco.dart';

const tabelasSincronizadas = [
  'categorias',
  'pessoas',
  'cartoes_de_credito',
  'contas_bancarias',
  'chaves_pix',
  'recorrencias',
  'boletos',
  'grupos',
  'membros_do_grupo',
  'compras',
  'parcelas',
  'cobrancas',
  'recebimentos',
  'transferencias',
  'investimentos',
  'movimentos_de_investimento',
  'valores_de_investimento',
  'entradas',
  'reservas',
  'movimentos_de_reserva',
  'pagamentos_de_grupo',
  'partes_de_pagamento',
];

const gravacoesGratuitasPorDia = 20000;
const limiteDiarioDeGravacoes = 14000;
const espacoGratuito = 1024 * 1024 * 1024;
const campoApagado = '_apagado';
const campoData = '_em';
const campoAparelho = '_aparelho';
const _loteMaximo = 400;
const _esperaDoServidor = Duration(seconds: 20);

Future<void> criarGatilhosDaNuvem(Banco banco) async {
  await banco.customStatement(
    'CREATE TEMP TABLE IF NOT EXISTS controle_da_nuvem '
    '(aplicando INTEGER NOT NULL)',
  );
  await banco.customStatement(
    'INSERT INTO controle_da_nuvem (aplicando) SELECT 0 '
    'WHERE NOT EXISTS (SELECT 1 FROM controle_da_nuvem)',
  );
  for (final tabela in tabelasSincronizadas) {
    for (final (evento, linha) in const [
      ('INSERT', 'NEW'),
      ('UPDATE', 'NEW'),
      ('DELETE', 'OLD'),
    ]) {
      final nome = 'nuvem_${tabela}_${evento.toLowerCase()}';
      await banco.customStatement('DROP TRIGGER IF EXISTS main.$nome');
      await banco.customStatement(
        'CREATE TEMP TRIGGER IF NOT EXISTS $nome '
        'AFTER $evento ON main."$tabela" '
        'WHEN (SELECT aplicando FROM controle_da_nuvem) = 0 BEGIN '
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

class MudancaRemota {
  const MudancaRemota({
    required this.id,
    required this.dados,
    required this.em,
    this.aparelho,
  });

  final int id;
  final Map<String, Object?>? dados;
  final DateTime em;
  final String? aparelho;
}

abstract interface class ArmazemRemoto {
  String get aparelho;

  Future<void> gravar(List<OperacaoRemota> operacoes);

  Stream<List<MudancaRemota>> mudancas(String tabela, DateTime desde);
}

class ArmazemFirestore implements ArmazemRemoto {
  ArmazemFirestore(this.usuarioId, this.aparelho);

  final String usuarioId;

  @override
  final String aparelho;

  CollectionReference<Map<String, dynamic>> _colecao(String tabela) =>
      FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuarioId)
          .collection(tabela);

  @override
  Future<void> gravar(List<OperacaoRemota> operacoes) async {
    final lote = FirebaseFirestore.instance.batch();
    for (final operacao in operacoes) {
      lote.set(_colecao(operacao.tabela).doc('${operacao.id}'), {
        ...operacao.dados ?? const {campoApagado: true},
        campoData: FieldValue.serverTimestamp(),
        campoAparelho: aparelho,
      });
    }
    try {
      await lote.commit().timeout(_esperaDoServidor);
    } on TimeoutException {
      return;
    }
  }

  @override
  Stream<List<MudancaRemota>> mudancas(String tabela, DateTime desde) =>
      _colecao(tabela)
          .where(campoData, isGreaterThan: Timestamp.fromDate(desde))
          .snapshots()
          .map(
            (retrato) => [
              for (final mudanca in retrato.docChanges)
                if (mudanca.type != DocumentChangeType.removed &&
                    mudanca.doc.data()?[campoData] is Timestamp)
                  _paraMudanca(mudanca.doc),
            ],
          );

  MudancaRemota _paraMudanca(DocumentSnapshot<Map<String, dynamic>> doc) {
    final dados = doc.data()!;
    return MudancaRemota(
      id: int.parse(doc.id),
      dados: dados[campoApagado] == true
          ? null
          : {
              for (final campo in dados.entries)
                if (!campo.key.startsWith('_')) campo.key: campo.value,
            },
      em: (dados[campoData] as Timestamp).toDate(),
      aparelho: dados[campoAparelho] as String?,
    );
  }
}

class Sincronizador {
  Sincronizador(this.banco, this.remoto);

  final Banco banco;
  final ArmazemRemoto remoto;
  final _colunas = <String, Set<String>>{};
  final _unicas = <String, List<List<String>>>{};

  TableInfo _tabela(String nome) =>
      banco.allTables.firstWhere((t) => t.actualTableName == nome);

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

  Future<Set<String>> _colunasDe(String tabela) async => _colunas[tabela] ??= {
    for (final linha
        in await banco.customSelect('PRAGMA table_info("$tabela")').get())
      linha.read<String>('name'),
  };

  Future<List<List<String>>> _unicasDe(String tabela) async {
    final salvas = _unicas[tabela];
    if (salvas != null) return salvas;
    final indices = <List<String>>[];
    for (final indice
        in await banco.customSelect('PRAGMA index_list("$tabela")').get()) {
      if (indice.read<int>('unique') != 1 ||
          indice.read<String>('origin') == 'pk') {
        continue;
      }
      final nome = indice.read<String>('name');
      indices.add([
        for (final coluna
            in await banco.customSelect('PRAGMA index_info("$nome")').get())
          coluna.read<String>('name'),
      ]);
    }
    return _unicas[tabela] = indices;
  }

  Future<bool> _temPendencia(String tabela, int id) async =>
      (await banco
          .customSelect(
            'SELECT 1 FROM fila_de_envio WHERE tabela = ? AND linha_id = ? '
            'LIMIT 1',
            variables: [Variable.withString(tabela), Variable.withInt(id)],
          )
          .getSingleOrNull()) !=
      null;

  Future<DateTime?> aplicar(String tabela, List<MudancaRemota> mudancas) async {
    if (mudancas.isEmpty) return null;
    final info = _tabela(tabela);
    final colunas = await _colunasDe(tabela);
    final unicas = await _unicasDe(tabela);
    DateTime? maisRecente;
    await banco.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await banco.transaction(() async {
        for (final mudanca in mudancas) {
          if (maisRecente == null || mudanca.em.isAfter(maisRecente!)) {
            maisRecente = mudanca.em;
          }
          if (mudanca.aparelho == remoto.aparelho ||
              await _temPendencia(tabela, mudanca.id)) {
            continue;
          }
          final dados = mudanca.dados;
          if (dados == null) {
            await _emSilencio(
              () => banco.customUpdate(
                'DELETE FROM "$tabela" WHERE id = ?',
                variables: [Variable.withInt(mudanca.id)],
                updates: {info},
                updateKind: UpdateKind.delete,
              ),
            );
            continue;
          }
          final linha = {
            for (final campo in dados.entries)
              if (colunas.contains(campo.key)) campo.key: campo.value,
            'id': mudanca.id,
          };
          if (!await _resolverConflitos(tabela, info, unicas, linha)) continue;
          final nomes = linha.keys.toList();
          await _emSilencio(
            () => banco.customUpdate(
              'INSERT INTO "$tabela" (${nomes.map((c) => '"$c"').join(', ')}) '
              'VALUES (${List.filled(nomes.length, '?').join(', ')}) '
              'ON CONFLICT(id) DO UPDATE SET '
              '${nomes.where((c) => c != 'id').map((c) => '"$c" = excluded."$c"').join(', ')}',
              variables: [for (final c in nomes) Variable(linha[c])],
              updates: {info},
            ),
          );
        }
      });
    } finally {
      await banco.customStatement('PRAGMA foreign_keys = ON');
    }
    return maisRecente;
  }

  Future<bool> _resolverConflitos(
    String tabela,
    TableInfo info,
    List<List<String>> unicas,
    Map<String, Object?> linha,
  ) async {
    final id = linha['id']! as int;
    for (final colunas in unicas) {
      if (colunas.any((c) => linha[c] == null)) continue;
      final outros = await banco
          .customSelect(
            'SELECT id FROM "$tabela" WHERE '
            '${colunas.map((c) => '"$c" = ?').join(' AND ')} AND id <> ?',
            variables: [
              for (final c in colunas) Variable(linha[c]),
              Variable.withInt(id),
            ],
          )
          .get();
      for (final outro in outros) {
        final idLocal = outro.read<int>('id');
        if (idLocal < id) {
          await banco.customStatement(
            'INSERT INTO fila_de_envio (tabela, linha_id) VALUES (?, ?)',
            [tabela, id],
          );
          return false;
        }
        await banco.customUpdate(
          'DELETE FROM "$tabela" WHERE id = ?',
          variables: [Variable.withInt(idLocal)],
          updates: {info},
          updateKind: UpdateKind.delete,
        );
      }
    }
    return true;
  }

  Future<void> _emSilencio(Future<void> Function() acao) async {
    await banco.customStatement('UPDATE controle_da_nuvem SET aplicando = 1');
    try {
      await acao();
    } finally {
      await banco.customStatement('UPDATE controle_da_nuvem SET aplicando = 0');
    }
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
