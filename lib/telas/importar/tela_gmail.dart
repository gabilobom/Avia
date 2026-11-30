import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dominio/boleto.dart';
import '../../dominio/busca_de_codigo.dart';
import '../../dominio/importacao.dart';
import '../../dominio/modelos.dart';
import '../../dominio/pix.dart';
import '../../servicos/aparelho.dart';
import '../../servicos/nuvem.dart';
import '../boletos/formulario_boleto.dart';
import '../comum/componentes.dart';

typedef _Resultado = ({
  EmailDeConta email,
  CodigoBoleto? codigo,
  String? pix,
  PdfDoEmail? pdf,
  String? aviso,
});

class TelaGmail extends ConsumerStatefulWidget {
  const TelaGmail({super.key});

  @override
  ConsumerState<TelaGmail> createState() => _TelaGmailState();
}

class _TelaGmailState extends ConsumerState<TelaGmail> {
  bool _buscando = false;
  String? _erro;
  List<_Resultado>? _resultados;

  Future<void> _buscar() async {
    final nuvem = ref.read(nuvemProvider);
    final aparelho = ref.read(aparelhoProvider);
    final hoje = ref.read(hojeProvider);
    setState(() {
      _buscando = true;
      _erro = null;
    });
    List<_Resultado>? resultados;
    String? erro;
    try {
      resultados = [];
      for (final email in await nuvem.buscarContasNoGmail()) {
        final codigos = <String, (CodigoBoleto, PdfDoEmail?)>{
          for (final codigo in encontrarCodigos(email.texto, hoje))
            codigo.codigoBarras: (codigo, null),
        };
        final protegidos = <PdfDoEmail>[];
        for (final pdf in email.pdfs) {
          try {
            final texto = await aparelho.textoDoPdf(pdf.dados);
            for (final codigo in encontrarCodigos(texto, hoje)) {
              codigos[codigo.codigoBarras] = (codigo, pdf);
            }
          } on PdfProtegido {
            protegidos.add(pdf);
          } on Exception {
            continue;
          }
        }
        final pix = encontrarPix(email.texto);
        for (final (codigo, pdf) in codigos.values) {
          resultados.add((
            email: email,
            codigo: codigo,
            pix: pix.firstOrNull,
            pdf: pdf ?? email.pdfs.firstOrNull,
            aviso: null,
          ));
        }
        if (codigos.isNotEmpty) continue;
        for (final copiaECola in pix) {
          resultados.add((
            email: email,
            codigo: null,
            pix: copiaECola,
            pdf: email.pdfs.firstOrNull,
            aviso: null,
          ));
        }
        for (final pdf in protegidos) {
          resultados.add((
            email: email,
            codigo: null,
            pix: null,
            pdf: pdf,
            aviso: 'PDF com senha: preencha manualmente.',
          ));
        }
      }
    } on SemPermissaoGoogle {
      erro = 'Sem permissão para ler o Gmail.';
    } on Exception catch (falha) {
      debugPrint('Falha no Gmail: $falha');
      erro = 'Não foi possível buscar. Confira a internet e tente de novo.';
    }
    if (!mounted) return;
    setState(() {
      _buscando = false;
      _erro = erro;
      _resultados = erro == null ? resultados : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final salvos = <String?>[
      for (final item
          in ref.watch(boletosProvider).value ?? const <BoletoDetalhado>[]) ...[
        item.boleto.codigoBarras,
        item.boleto.linhaDigitavel,
        item.boleto.chavePix,
      ],
    ];
    final resultados = _resultados;
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar no Gmail')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Procura boletos e Pix dos últimos 60 dias, no texto do '
              'e-mail e nos PDFs, só para leitura. '
              'Nada é salvo sem você conferir.\n\n'
              'Existem boletos falsos por e-mail: confira o remetente e, no '
              'app do banco, quem vai receber.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _buscando ? null : _buscar,
              icon: const Icon(Icons.search),
              label: Text(_buscando ? 'Buscando…' : 'Buscar boletos'),
            ),
            if (_buscando)
              const Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              ),
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _erro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (resultados != null && resultados.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Nenhum boleto encontrado.'),
              ),
            for (final r in resultados ?? const <_Resultado>[])
              _cartao(context, r, salvos),
          ],
        ),
      ),
    );
  }

  Widget _cartao(BuildContext context, _Resultado r, List<String?> salvos) {
    final codigo = r.codigo;
    final pix = r.pix;
    final repetido =
        (codigo != null && jaCadastrado(codigo, salvos)) ||
        (codigo == null && pix != null && salvos.contains(pix));
    final valor =
        codigo?.valorCentavos ??
        (pix == null ? null : valorDoPixCopiaECola(pix));
    final assunto = r.email.assunto.trim();
    final detalhes = [
      'De: ${r.email.remetente}',
      ?r.pdf?.nome,
      if (codigo != null)
        'Código de barras'
      else if (pix != null)
        'Pix copia e cola',
      if (valor != null) formatarCentavos(valor),
      if (codigo?.vencimento case final data?) 'vence ${formatarData(data)}',
      ?r.aviso,
      if (repetido) 'Já cadastrado',
    ].join('\n');
    return Card(
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        enabled: !repetido,
        title: Text(
          assunto.isEmpty ? r.pdf?.nome ?? 'E-mail sem assunto' : assunto,
        ),
        subtitle: Text(detalhes),
        onTap: () => abrirTela(
          context,
          FormularioBoleto(
            inicial: BoletoInicial(
              codigo: codigo?.linhaDigitavel ?? '',
              pix: pix,
              descricao: r.pdf != null
                  ? descricaoDoArquivo(r.pdf!.nome)
                  : assunto.isEmpty
                  ? null
                  : assunto.length > 120
                  ? assunto.substring(0, 120)
                  : assunto,
              anexoNome: r.pdf?.nome,
              anexo: r.pdf?.dados,
            ),
          ),
        ),
      ),
    );
  }
}
