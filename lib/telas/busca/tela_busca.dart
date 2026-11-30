import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dominio/busca.dart';
import '../ajustes/tela_categorias.dart';
import '../ajustes/tela_chaves.dart';
import '../boletos/item_boleto.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';
import '../comum/cores.dart';
import '../financas/formulario_entrada.dart';
import '../grupos/tela_grupo.dart';
import '../pessoas/tela_extrato.dart';

const _limitePorSecao = 30;

class TelaBusca extends ConsumerStatefulWidget {
  const TelaBusca({super.key});

  @override
  ConsumerState<TelaBusca> createState() => _TelaBuscaState();
}

class _TelaBuscaState extends ConsumerState<TelaBusca> {
  String _termo = '';

  @override
  Widget build(BuildContext context) {
    final termo = _termo.trim();
    final textos = Theme.of(context).textTheme;
    bool achou(List<String?> campos, [int? valor]) =>
        combina(termo, textos: campos, valor: valor);

    final boletos = [
      for (final item in ref.watch(boletosProvider).value ?? const [])
        if (achou([
          item.boleto.descricao,
          item.responsavel?.nome,
          item.codigo,
          item.boleto.chavePix,
        ], item.boleto.valorCentavos))
          item,
    ]..sort((a, b) => b.boleto.vencimento.compareTo(a.boleto.vencimento));
    final cobrancas = [
      for (final item in ref.watch(cobrancasProvider).value ?? const [])
        if (achou([item.titulo, item.pessoa.nome], item.cobranca.valor)) item,
    ]..sort((a, b) => b.cobranca.vencimento.compareTo(a.cobranca.vencimento));
    final entradas = [
      for (final entrada in ref.watch(entradasProvider).value ?? const [])
        if (achou([entrada.descricao, entrada.tipo.rotulo], entrada.valor))
          entrada,
    ]..sort((a, b) => b.data.compareTo(a.data));
    final pessoas = [
      for (final pessoa in ref.watch(pessoasProvider).value ?? const [])
        if (pessoa.ativo &&
            !pessoa.ehEu &&
            achou([pessoa.nome, pessoa.telefone]))
          pessoa,
    ];
    final grupos = [
      for (final item in ref.watch(gruposProvider).value ?? const [])
        if (achou([item.grupo.nome, ...item.membros.map((m) => m.pessoa.nome)]))
          item,
    ];
    final categorias = [
      for (final categoria in ref.watch(categoriasProvider).value ?? const [])
        if (achou([categoria.nome])) categoria,
    ];
    final chaves = [
      for (final chave in ref.watch(chavesPixProvider).value ?? const [])
        if (achou([chave.apelido, chave.chave, chave.titular])) chave,
    ];

    Widget titulo(String texto, int quantidade) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        quantidade > _limitePorSecao
            ? '$texto ($quantidade, mostrando $_limitePorSecao)'
            : '$texto ($quantidade)',
        style: textos.titleMedium,
      ),
    );
    final nada =
        boletos.isEmpty &&
        cobrancas.isEmpty &&
        entradas.isEmpty &&
        pessoas.isEmpty &&
        grupos.isEmpty &&
        categorias.isEmpty &&
        chaves.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Buscar conta, pessoa, valor…',
            border: InputBorder.none,
          ),
          onChanged: (texto) => setState(() => _termo = texto),
        ),
      ),
      body: SafeArea(
        child: termo.isEmpty
            ? const Vazio(
                'Procure por nome da conta, pessoa, grupo, categoria, chave '
                'Pix ou valor.',
              )
            : nada
            ? const Vazio('Nada encontrado.')
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  if (boletos.isNotEmpty) ...[
                    titulo('Contas', boletos.length),
                    for (final item in boletos.take(_limitePorSecao))
                      ItemBoleto(item),
                  ],
                  if (cobrancas.isNotEmpty) ...[
                    titulo('Cobranças', cobrancas.length),
                    for (final item in cobrancas.take(_limitePorSecao))
                      ItemCobranca(item),
                  ],
                  if (entradas.isNotEmpty) ...[
                    titulo('Entradas', entradas.length),
                    for (final entrada in entradas.take(_limitePorSecao))
                      ListTile(
                        leading: const Icon(Icons.savings),
                        title: Text(entrada.descricao),
                        subtitle: Text(
                          '${entrada.tipo.rotulo} · '
                          '${formatarData(entrada.data)}',
                        ),
                        trailing: Text(formatarCentavos(entrada.valor)),
                        onTap: () => abrirTela(
                          context,
                          FormularioEntrada(entrada: entrada),
                        ),
                      ),
                  ],
                  if (pessoas.isNotEmpty) ...[
                    titulo('Pessoas', pessoas.length),
                    for (final pessoa in pessoas.take(_limitePorSecao))
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(pessoa.nome),
                        subtitle: pessoa.telefone == null
                            ? null
                            : Text(pessoa.telefone!),
                        onTap: () =>
                            abrirTela(context, TelaExtrato(pessoa: pessoa)),
                      ),
                  ],
                  if (grupos.isNotEmpty) ...[
                    titulo('Grupos', grupos.length),
                    for (final item in grupos.take(_limitePorSecao))
                      ListTile(
                        leading: const Icon(Icons.luggage),
                        title: Text(item.grupo.nome),
                        subtitle: Text(
                          item.membros.map((m) => m.pessoa.nome).join(', '),
                        ),
                        onTap: () => abrirTela(
                          context,
                          TelaGrupo(grupoId: item.grupo.id),
                        ),
                      ),
                  ],
                  if (categorias.isNotEmpty) ...[
                    titulo('Categorias', categorias.length),
                    for (final categoria in categorias.take(_limitePorSecao))
                      ListTile(
                        leading: CircleAvatar(
                          radius: 10,
                          backgroundColor: corDe(categoria.cor),
                        ),
                        title: Text(categoria.nome),
                        onTap: () => abrirTela(
                          context,
                          FormularioCategoria(categoria: categoria),
                        ),
                      ),
                  ],
                  if (chaves.isNotEmpty) ...[
                    titulo('Chaves Pix', chaves.length),
                    for (final chave in chaves.take(_limitePorSecao))
                      ListTile(
                        leading: const Icon(Icons.pix),
                        title: Text(chave.apelido),
                        subtitle: Text(chave.chave),
                        onTap: () => abrirTela(context, const TelaChaves()),
                      ),
                  ],
                ],
              ),
      ),
    );
  }
}
