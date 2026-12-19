import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' hide Query;
import 'package:shared_preferences/shared_preferences.dart';

import '../dados/banco.dart';
import 'sincronizacao.dart';

const _porLote = 400;
const _esperaDoServidor = Duration(seconds: 30);

abstract interface class DadosDaConta {
  /// Apaga tudo que a conta gravou na nuvem, inclusive o que compartilhou.
  Future<void> apagar(String usuarioId);
}

class DadosNoFirestore implements DadosDaConta {
  @override
  Future<void> apagar(String usuarioId) async {
    final banco = FirebaseFirestore.instance;
    final pasta = banco.collection('usuarios').doc(usuarioId);
    await _esvaziar(
      banco
          .collection('parcelas_compartilhadas')
          .where('credorId', isEqualTo: usuarioId),
    );
    for (final tabela in [...tabelasSincronizadas, 'perfil']) {
      await _esvaziar(pasta.collection(tabela));
    }
  }

  Future<void> _esvaziar(Query<Map<String, dynamic>> consulta) async {
    while (true) {
      // Do servidor: o que está guardado no aparelho pode estar incompleto.
      final achados = await consulta
          .limit(_porLote)
          .get(const GetOptions(source: Source.server))
          .timeout(_esperaDoServidor);
      if (achados.docs.isEmpty) return;
      final lote = FirebaseFirestore.instance.batch();
      for (final documento in achados.docs) {
        lote.delete(documento.reference);
      }
      await lote.commit().timeout(_esperaDoServidor);
    }
  }
}

/// Deixa o banco deste aparelho como novo, só com a pessoa "Eu".
Future<void> esvaziarBanco(Banco banco) async {
  await banco.customStatement('PRAGMA foreign_keys = OFF');
  try {
    await banco.customStatement('PRAGMA secure_delete = ON');
    await banco.transaction(() async {
      for (final tabela in banco.allTables) {
        if (tabela.actualTableName == banco.filaDeEnvio.actualTableName) {
          continue;
        }
        await banco.delete(tabela).go();
      }
      await banco
          .into(banco.pessoas)
          .insert(PessoasCompanion.insert(nome: 'Eu', ehEu: const Value(true)));
      // Por último: apagar as linhas acima também entra na fila.
      await banco.delete(banco.filaDeEnvio).go();
    });
  } finally {
    await banco.customStatement('PRAGMA foreign_keys = ON');
  }
}

/// Para os dados voltarem à nuvem se a exclusão parar no meio e a pessoa
/// continuar usando o app.
Future<void> reenviarTudoDepois(String nomeDoBanco) async =>
    (await SharedPreferences.getInstance()).remove(
      'nuvem_enviou_tudo_$nomeDoBanco',
    );

/// Tira do aparelho o que as preferências guardam desta conta. Aparência e
/// outros ajustes do aparelho ficam.
Future<void> esquecerConta(String usuarioId, String nomeDoBanco) async {
  final preferencias = await SharedPreferences.getInstance();
  for (final chave in [
    'acesso_$usuarioId',
    'foto_do_perfil_$usuarioId',
    'foto_do_perfil_pendente_$usuarioId',
    'nuvem_enviou_tudo_$nomeDoBanco',
    'backup_$nomeDoBanco',
    'avisos_adiados',
    'drive_automatico',
    for (final tabela in tabelasSincronizadas)
      'nuvem_desde_${nomeDoBanco}_$tabela',
  ]) {
    await preferencias.remove(chave);
  }
}
