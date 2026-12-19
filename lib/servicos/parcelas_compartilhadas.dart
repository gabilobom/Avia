import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/datas.dart';
import '../dados/tabelas.dart';
import '../dominio/modelos.dart';

class ParcelaCompartilhada {
  const ParcelaCompartilhada({
    required this.id,
    required this.credorId,
    required this.credorNome,
    required this.credorEmail,
    required this.devedorEmail,
    this.credorPix,
    this.avisadoEm,
    required this.descricao,
    required this.parcela,
    required this.totalParcelas,
    required this.mensal,
    required this.valor,
    required this.recebido,
    required this.vencimento,
    this.pago,
    this.codigo,
    this.pix,
    this.semValor = false,
    this.dinheiroDoCredor = false,
  });

  final String id;
  final String credorId;
  final String credorNome;
  final String credorEmail;
  final String devedorEmail;

  /// Chave Pix do credor, para o devedor pagar sem precisar perguntar.
  final String? credorPix;

  /// Quando o devedor avisou que pagou. O credor continua sendo quem dá
  /// baixa: isto é um recado, não um recebimento.
  final DateTime? avisadoEm;

  final String descricao;
  final int parcela;
  final int totalParcelas;
  final bool mensal;
  final int valor;
  final int recebido;
  final DateTime vencimento;

  /// Só nas contas a pagar: quem lançou já marcou como paga. Nulo nas
  /// parcelas, que são quitadas pelo que foi recebido.
  final bool? pago;

  /// Código de barras ou Pix da própria conta, para pagar direto a ela.
  final String? codigo;
  final String? pix;

  final bool semValor;

  /// Quem lançou entrega o dinheiro: é para pagar, mas não é gasto meu.
  final bool dinheiroDoCredor;

  bool get ehConta => pago != null;

  int get saldo => valor > recebido ? valor - recebido : 0;

  bool get quitada => pago ?? saldo == 0;

  bool get avisada => !quitada && avisadoEm != null;

  String get titulo =>
      totalParcelas > 1 ? '$descricao ($parcela/$totalParcelas)' : descricao;
}

abstract interface class CanalCompartilhado {
  Stream<List<ParcelaCompartilhada>> recebidas(String meuEmail);

  /// As que eu publiquei e que o devedor já disse que pagou.
  Stream<List<ParcelaCompartilhada>> avisadas(String meuId);

  Future<void> publicar({
    required String credorId,
    required String credorNome,
    required String credorEmail,
    required List<CobrancaDetalhada> cobrancas,
    required List<BoletoDetalhado> boletos,
    String? credorPix,
  });

  /// O devedor avisa que pagou. Passe nulo para desfazer o aviso.
  Future<void> avisarPagamento(ParcelaCompartilhada item, DateTime? quando);
}

String idDaConta(String credorId, int boletoId) => '${credorId}_b$boletoId';

/// Os documentos das contas a pagar que cabem a outra pessoa com e-mail
/// cadastrado, por id.
///
/// Conta já paga só continua se [publicadas] já a tinha: assim quem recebeu vê
/// que foi paga, sem receber de uma vez o histórico inteiro.
Map<String, Map<String, Object?>> contasParaPublicar({
  required String credorId,
  required String credorNome,
  required String credorEmail,
  required List<BoletoDetalhado> boletos,
  required Set<String> publicadas,
}) {
  final meuEmail = credorEmail.trim().toLowerCase();
  final contas = <String, Map<String, Object?>>{};
  for (final item in boletos) {
    final boleto = item.boleto;
    final pessoa = item.responsavel;
    final email = pessoa?.email?.trim().toLowerCase() ?? '';
    if (pessoa == null || pessoa.ehEu || item.ehFatura) continue;
    if (email.isEmpty || email == meuEmail) continue;
    final id = idDaConta(credorId, boleto.id);
    final pago = boleto.pagoEm != null;
    if (pago && !publicadas.contains(id)) continue;
    final valor = pago
        ? boleto.valorPago ?? boleto.valorCentavos
        : boleto.valorCentavos;
    contas[id] = {
      'tipo': 'conta',
      'credorId': credorId,
      'credorNome': credorNome,
      'credorEmail': meuEmail,
      'devedorEmail': email,
      'descricao': boleto.descricao,
      'parcela': 1,
      'totalParcelas': 1,
      'mensal': false,
      'valor': valor,
      'recebido': pago ? valor ?? 0 : 0,
      'pago': pago,
      'vencimento': dataParaTexto(boleto.vencimento),
      'codigo': item.codigo,
      'pix': boleto.chavePix,
      'dinheiroDoCredor': boleto.quemArca == QuemArca.eu,
    };
  }
  return contas;
}

class CanalCompartilhadoFirestore implements CanalCompartilhado {
  static const _colecaoNome = 'parcelas_compartilhadas';

  CollectionReference<Map<String, dynamic>> get _colecao =>
      FirebaseFirestore.instance.collection(_colecaoNome);

  @override
  Stream<List<ParcelaCompartilhada>> recebidas(String meuEmail) {
    final normalizado = meuEmail.trim().toLowerCase();
    if (normalizado.isEmpty) return Stream.value(const []);
    return _colecao
        .where('devedorEmail', isEqualTo: normalizado)
        .snapshots()
        .map((retrato) {
          final itens = <ParcelaCompartilhada>[];
          for (final doc in retrato.docs) {
            final item = parcelaDeMapa(doc.id, doc.data());
            if (item != null) itens.add(item);
          }
          itens.sort((a, b) => a.vencimento.compareTo(b.vencimento));
          return itens;
        });
  }

  @override
  Stream<List<ParcelaCompartilhada>> avisadas(String meuId) =>
      _colecao.where('credorId', isEqualTo: meuId).snapshots().map((retrato) {
        final itens = <ParcelaCompartilhada>[];
        for (final doc in retrato.docs) {
          final item = parcelaDeMapa(doc.id, doc.data());
          if (item != null && item.avisada) itens.add(item);
        }
        return itens;
      });

  @override
  Future<void> avisarPagamento(ParcelaCompartilhada item, DateTime? quando) =>
      _colecao.doc(item.id).set({
        'avisadoEm': quando == null ? null : dataParaTexto(quando),
      }, SetOptions(merge: true));

  @override
  Future<void> publicar({
    required String credorId,
    required String credorNome,
    required String credorEmail,
    required List<CobrancaDetalhada> cobrancas,
    required List<BoletoDetalhado> boletos,
    String? credorPix,
  }) async {
    final compartilhadas = <String, Map<String, Object?>>{};
    for (final item in cobrancas) {
      final email = item.pessoa.email?.trim().toLowerCase();
      if (email == null || email.isEmpty) continue;
      if (email == credorEmail.trim().toLowerCase()) continue;
      final id = '${credorId}_${item.cobranca.id}';
      compartilhadas[id] = {
        'credorId': credorId,
        'credorNome': credorNome,
        'credorEmail': credorEmail.trim().toLowerCase(),
        'credorPix': credorPix,
        'devedorEmail': email,
        'cobrancaId': item.cobranca.id,
        'descricao': item.compra.descricao,
        'parcela': item.parcela.numero,
        'totalParcelas': item.compra.qtdParcelas,
        'mensal': item.compra.mensal,
        'valor': item.cobranca.valor,
        'recebido': item.recebido,
        'vencimento': dataParaTexto(item.cobranca.vencimento),
      };
    }

    final existentes = await _colecao
        .where('credorId', isEqualTo: credorId)
        .get();
    final atuais = {for (final doc in existentes.docs) doc.id: doc.data()};
    compartilhadas.addAll(
      contasParaPublicar(
        credorId: credorId,
        credorNome: credorNome,
        credorEmail: credorEmail,
        boletos: boletos,
        publicadas: atuais.keys.toSet(),
      ),
    );
    // Com a sincronização no meio, a conta pode chegar antes da pessoa. Até lá
    // não dá para saber se ela deixou de ser compartilhada.
    final semPessoaAinda = {
      for (final item in boletos)
        if (item.boleto.responsavelId != null && item.responsavel == null)
          idDaConta(credorId, item.boleto.id),
    };

    final pendentes = <void Function(WriteBatch)>[
      for (final doc in existentes.docs)
        if (!compartilhadas.containsKey(doc.id) &&
            !semPessoaAinda.contains(doc.id))
          (lote) => lote.delete(doc.reference),
      for (final entry in compartilhadas.entries)
        if (atuais[entry.key] == null ||
            !_mesmosDados(atuais[entry.key]!, entry.value))
          (lote) => lote.set(
            _colecao.doc(entry.key),
            {
              ...entry.value,
              // Passou para outra pessoa: o aviso era da anterior.
              if (atuais[entry.key] case final antes?
                  when antes['devedorEmail'] != entry.value['devedorEmail'])
                'avisadoEm': null,
              'atualizadoEm': FieldValue.serverTimestamp(),
            },
            // Sem merge o aviso de pagamento do devedor se perderia a cada
            // republicação do credor.
            SetOptions(merge: true),
          ),
    ];

    for (var i = 0; i < pendentes.length; i += 400) {
      final lote = FirebaseFirestore.instance.batch();
      final fim = i + 400 > pendentes.length ? pendentes.length : i + 400;
      for (var j = i; j < fim; j++) {
        pendentes[j](lote);
      }
      await lote.commit();
    }
  }

  static bool _mesmosDados(Map<String, dynamic> a, Map<String, Object?> b) {
    for (final entry in b.entries) {
      if (a[entry.key] != entry.value) return false;
    }
    return true;
  }
}

ParcelaCompartilhada? parcelaDeMapa(String id, Map<String, dynamic> dados) {
  final vencimentoTexto = dados['vencimento'] as String?;
  final valor = dados['valor'] as int?;
  final ehConta = dados['tipo'] == 'conta';
  final descricao = dados['descricao'] as String?;
  if (vencimentoTexto == null ||
      (valor == null && !ehConta) ||
      descricao == null) {
    return null;
  }
  final vencimento = DateTime.tryParse(vencimentoTexto);
  if (vencimento == null) return null;
  return ParcelaCompartilhada(
    id: id,
    credorId: dados['credorId'] as String? ?? '',
    credorNome:
        dados['credorNome'] as String? ??
        dados['credorEmail'] as String? ??
        'Outro usuário',
    credorEmail: dados['credorEmail'] as String? ?? '',
    devedorEmail: dados['devedorEmail'] as String? ?? '',
    credorPix: dados['credorPix'] as String?,
    avisadoEm: switch (dados['avisadoEm']) {
      final String texto => DateTime.tryParse(texto),
      _ => null,
    },
    descricao: descricao,
    parcela: dados['parcela'] as int? ?? 1,
    totalParcelas: dados['totalParcelas'] as int? ?? 1,
    mensal: dados['mensal'] as bool? ?? false,
    valor: valor ?? 0,
    semValor: valor == null,
    pago: ehConta ? dados['pago'] == true : null,
    codigo: dados['codigo'] as String?,
    pix: dados['pix'] as String?,
    dinheiroDoCredor: dados['dinheiroDoCredor'] == true,
    recebido: dados['recebido'] as int? ?? 0,
    vencimento: vencimento,
  );
}
