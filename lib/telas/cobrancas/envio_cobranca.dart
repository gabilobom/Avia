import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../dados/banco.dart';
import '../../dominio/mensagens.dart';
import '../../dominio/modelos.dart';
import '../../dominio/pix.dart';
import '../ajustes/formulario_chave.dart';
import '../comum/componentes.dart';
import '../comum/whatsapp.dart';

void abrirCobrancaDaPessoa(BuildContext context, Pessoa pessoa) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _EnvioCobranca(pessoa: pessoa, mes: DateTime.now()),
  );
}

void abrirEnvioDoGrupo(BuildContext context, Pessoa pessoa, Grupo grupo) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _EnvioCobranca(pessoa: pessoa, mes: DateTime.now(), grupo: grupo),
  );
}

void abrirEnvioDeCobranca(BuildContext context, CobrancaDetalhada item) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _EnvioCobranca(pessoa: item.pessoa, mes: item.cobranca.vencimento),
  );
}

class _EnvioCobranca extends ConsumerStatefulWidget {
  const _EnvioCobranca({required this.pessoa, required this.mes, this.grupo});

  final Grupo? grupo;

  final Pessoa pessoa;
  final DateTime mes;

  @override
  ConsumerState<_EnvioCobranca> createState() => _EnvioCobrancaState();
}

class _EnvioCobrancaState extends ConsumerState<_EnvioCobranca> {
  int? _chaveId;

  @override
  Widget build(BuildContext context) {
    final pessoa = widget.pessoa;
    final grupo = widget.grupo;
    final todas = ref.watch(cobrancasProvider).value ?? const [];
    final itens = grupo == null
        ? cobrancasDoMes(todas, pessoaId: pessoa.id, mes: widget.mes)
        : todas
              .where(
                (c) =>
                    c.compra.grupoId == grupo.id &&
                    c.pessoa.id == pessoa.id &&
                    c.saldo > 0,
              )
              .toList();
    final chaves = ref.watch(chavesPixProvider).value ?? const <ChavePix>[];
    final chave =
        chaves.where((c) => c.id == _chaveId).firstOrNull ?? chaves.firstOrNull;
    final mensagem = grupo == null
        ? mensagemDeCobranca(
            nome: pessoa.nome,
            mes: widget.mes,
            itens: itens,
            chavePix: chave?.chave,
          )
        : mensagemDoGrupo(
            nome: pessoa.nome,
            grupo: grupo.nome,
            itens: itens,
            chavePix: chave?.chave,
          );

    final copiaECola = chave == null
        ? null
        : pixCopiaECola(
            tipo: chave.tipo,
            chave: chave.chave,
            titular: chave.titular ?? '',
            cidade: chave.cidade ?? '',
            centavos: itens.fold(0, (soma, item) => soma + item.saldo),
          );

    Future<void> enviarCobranca() async {
      final repositorio = ref.read(repositorioProvider);
      final ids = [for (final item in itens) item.cobranca.id];
      final abriu = await enviarNoWhatsApp(
        context,
        ref,
        mensagem,
        telefone: pessoa.telefone,
      );
      if (!abriu || !context.mounted) return;
      if (!await perguntarSeEnviou(context)) return;
      await repositorio.marcarCobrancasEnviadas(ids, DateTime.now());
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              'Cobrar ${pessoa.nome}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (itens.isEmpty)
              Text(
                grupo == null
                    ? 'Nada em aberto até este mês.'
                    : 'Nada em aberto neste grupo.',
              )
            else
              Text(mensagem),
            FilledButton.icon(
              onPressed: itens.isEmpty ? null : enviarCobranca,
              icon: const Icon(Icons.message),
              label: const Text('1. Enviar cobrança'),
            ),
            if (chave == null)
              OutlinedButton.icon(
                onPressed: () => abrirTela(context, const FormularioChave()),
                icon: const Icon(Icons.add),
                label: const Text('Cadastrar chave Pix'),
              )
            else ...[
              DropdownButtonFormField<int>(
                key: ValueKey((chaves.length, chave.id)),
                initialValue: chave.id,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Chave Pix'),
                items: [
                  for (final c in chaves)
                    DropdownMenuItem(
                      value: c.id,
                      child: Text(
                        '${c.apelido} · ${c.chave}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (id) => setState(() => _chaveId = id),
              ),
              OutlinedButton.icon(
                onPressed: () => enviarNoWhatsApp(
                  context,
                  ref,
                  chave.chave,
                  telefone: pessoa.telefone,
                ),
                icon: const Icon(Icons.pix),
                label: const Text('2. Enviar só a chave Pix'),
              ),
              if (copiaECola != null)
                OutlinedButton.icon(
                  onPressed: () => enviarNoWhatsApp(
                    context,
                    ref,
                    copiaECola,
                    telefone: pessoa.telefone,
                  ),
                  icon: const Icon(Icons.content_paste_go),
                  label: const Text('Enviar Pix Copia e Cola com o total'),
                )
              else if (itens.isNotEmpty)
                const Text(
                  'Para o Pix Copia e Cola, informe titular e cidade na chave.',
                ),
            ],
          ],
        ),
      ),
    );
  }
}
