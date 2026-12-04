import '../comum/valores.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../comum/campo_de_valor.dart';
import '../../app/provedores.dart';
import '../../core/datas.dart';
import '../../core/dinheiro.dart';
import '../../dados/banco.dart';
import '../../dados/repositorio.dart';
import '../../dominio/modelos.dart';
import '../comum/componentes.dart';

final _movimentosProvider = StreamProvider.autoDispose
    .family<List<MovimentoDeReserva>, int>(
      (ref, id) => ref.watch(repositorioProvider).observarMovimentos(id),
    );

class CartaoDeReservas extends ConsumerWidget {
  const CartaoDeReservas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservas =
        ref.watch(reservasProvider).value ?? const <ReservaComSaldo>[];
    final total = reservas.fold(0, (s, r) => s + r.saldo);
    final textos = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Reservas e investimentos',
                    style: textos.titleLarge,
                  ),
                ),
                Text(mostrarCentavos(total), style: textos.titleSmall),
              ],
            ),
            for (final item in reservas)
              InkWell(
                onTap: () =>
                    abrirTela(context, TelaReserva(id: item.reserva.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(item.reserva.nome)),
                          Text(mostrarCentavos(item.saldo)),
                        ],
                      ),
                      if (item.reserva.meta case final meta?)
                        LinearProgressIndicator(
                          value: (item.saldo / meta).clamp(0, 1),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                    ],
                  ),
                ),
              ),
            TextButton.icon(
              onPressed: () => abrirTela(context, const FormularioReserva()),
              icon: const Icon(Icons.savings),
              label: const Text('Nova reserva'),
            ),
          ],
        ),
      ),
    );
  }
}

class FormularioReserva extends ConsumerStatefulWidget {
  const FormularioReserva({super.key, this.reserva});

  final Reserva? reserva;

  @override
  ConsumerState<FormularioReserva> createState() => _FormularioReservaState();
}

class _FormularioReservaState extends ConsumerState<FormularioReserva> {
  final _chave = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.reserva?.nome);
  late final _meta = TextEditingController(
    text: switch (widget.reserva?.meta) {
      final int valor => centavosParaCampo(valor),
      null => '',
    },
  );

  @override
  void dispose() {
    _nome.dispose();
    _meta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reserva = widget.reserva;
    return Formulario(
      titulo: reserva == null ? 'Nova reserva' : 'Reserva',
      chave: _chave,
      aoSalvar: () => ref
          .read(repositorioProvider)
          .salvarReserva(
            id: reserva?.id,
            nome: _nome.text.trim(),
            meta: lerCentavos(_meta.text),
          ),
      aoExcluir: reserva == null
          ? null
          : () async {
              final navegador = Navigator.of(context);
              final repositorio = ref.read(repositorioProvider);
              if (!await confirmarExclusao(
                context,
                'A reserva e o histórico dela serão apagados.',
              )) {
                return;
              }
              await repositorio.excluirReserva(reserva.id);
              navegador
                ..pop()
                ..pop();
            },
      campos: [
        TextFormField(
          controller: _nome,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nome (ex.: Reserva de emergência, Tesouro)',
          ),
          validator: (texto) => texto!.trim().isEmpty ? 'Informe o nome' : null,
        ),
        TextFormField(
          controller: _meta,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(
            labelText: 'Meta (opcional)',
            prefixText: 'R\$ ',
          ),
          validator: (texto) =>
              texto!.trim().isNotEmpty && (lerCentavos(texto) ?? 0) <= 0
              ? 'Valor inválido'
              : null,
        ),
      ],
    );
  }
}

class TelaReserva extends ConsumerWidget {
  const TelaReserva({super.key, required this.id});

  final int id;

  Future<void> _movimentar(
    BuildContext context,
    WidgetRef ref, {
    required bool guardar,
  }) async {
    final repositorio = ref.read(repositorioProvider);
    final hoje = ref.read(hojeProvider);
    final mensageiro = ScaffoldMessenger.of(context);
    var texto = '';
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text(guardar ? 'Quanto guardou?' : 'Quanto retirou?'),
        content: TextField(
          autofocus: true,
          keyboardType: tecladoDeValor,
          inputFormatters: formatoDeValor,
          decoration: const InputDecoration(prefixText: 'R\$ '),
          onChanged: (valor) => texto = valor,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Registrar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    final valor = lerCentavos(texto) ?? 0;
    try {
      await repositorio.movimentarReserva(id, guardar ? valor : -valor, hoje);
    } on AlteracaoNaoPermitida catch (erro) {
      mensageiro.showSnackBar(SnackBar(content: Text(erro.motivo)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref
        .watch(reservasProvider)
        .value
        ?.where((r) => r.reserva.id == id)
        .firstOrNull;
    if (item == null) return const Scaffold();
    final movimentos =
        ref.watch(_movimentosProvider(id)).value ??
        const <MovimentoDeReserva>[];
    final textos = Theme.of(context).textTheme;
    final meta = item.reserva.meta;
    return Scaffold(
      appBar: AppBar(
        title: Text(item.reserva.nome),
        actions: [
          IconButton(
            tooltip: 'Editar reserva',
            onPressed: () =>
                abrirTela(context, FormularioReserva(reserva: item.reserva)),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(mostrarCentavos(item.saldo), style: textos.headlineMedium),
            if (meta != null) ...[
              Text('de ${mostrarCentavos(meta)}'),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (item.saldo / meta).clamp(0, 1),
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _movimentar(context, ref, guardar: true),
                    icon: const Icon(Icons.add),
                    label: const Text('Guardar'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _movimentar(context, ref, guardar: false),
                    icon: const Icon(Icons.remove),
                    label: const Text('Retirar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final movimento in movimentos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  movimento.valor > 0 ? Icons.south_west : Icons.north_east,
                ),
                title: Text(movimento.valor > 0 ? 'Guardado' : 'Retirado'),
                subtitle: Text(formatarData(movimento.data)),
                trailing: Text(mostrarCentavos(movimento.valor.abs())),
              ),
          ],
        ),
      ),
    );
  }
}
