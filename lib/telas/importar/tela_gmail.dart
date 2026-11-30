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
import '../../servicos/aparelho.dart';
import '../../servicos/nuvem.dart';
import '../boletos/formulario_boleto.dart';
import '../comum/componentes.dart';

typedef _Resultado = ({PdfDeEmail email, CodigoBoleto? codigo, String? aviso});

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
      for (final email in await nuvem.buscarPdfsNoGmail()) {
        try {
          final texto = await aparelho.textoDoPdf(email.dados);
          final codigos = encontrarCodigos(texto, hoje);
          if (codigos.isEmpty) continue;
          for (final codigo in codigos) {
            resultados.add((email: email, codigo: codigo, aviso: null));
          }
        } on PdfProtegido {
          resultados.add((
            email: email,
            codigo: null,
            aviso: 'PDF com senha: preencha manualmente.',
          ));
        } on Exception {
          continue;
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
              'Procura PDFs de boleto dos últimos 60 dias, só para leitura. '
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
    final repetido = codigo != null && jaCadastrado(codigo, salvos);
    final detalhes = [
      'De: ${r.email.remetente}',
      r.email.nome,
      if (codigo?.valorCentavos case final valor?) formatarCentavos(valor),
      if (codigo?.vencimento case final data?) 'vence ${formatarData(data)}',
      ?r.aviso,
      if (repetido) 'Já cadastrado',
    ].join('\n');
    return Card(
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        enabled: !repetido,
        title: Text(r.email.assunto.isEmpty ? r.email.nome : r.email.assunto),
        subtitle: Text(detalhes),
        onTap: () => abrirTela(
          context,
          FormularioBoleto(
            inicial: BoletoInicial(
              codigo: codigo?.linhaDigitavel ?? '',
              descricao: descricaoDoArquivo(r.email.nome),
              anexoNome: r.email.nome,
              anexo: r.email.dados,
            ),
          ),
        ),
      ),
    );
  }
}
