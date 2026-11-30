import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../core/dinheiro.dart';
import '../../dominio/resumo.dart';
import '../ajustes/tela_chaves.dart';
import '../boletos/formulario_boleto.dart';
import '../boletos/item_boleto.dart';
import '../cobrancas/item_cobranca.dart';
import '../comum/componentes.dart';

class TelaInicio extends ConsumerWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boletos = ref.watch(boletosProvider);
    final cobrancas = ref.watch(cobrancasProvider);
    final hoje = ref.watch(hojeProvider);

    final AsyncValue<({bool vazio, Resumo resumo})> dados = switch ((
      boletos,
      cobrancas,
    )) {
      (AsyncData(value: final b), AsyncData(value: final c)) => AsyncData((
        vazio: b.isEmpty && c.isEmpty,
        resumo: montarResumo(boletos: b, cobrancas: c, hoje: hoje),
      )),
      (AsyncError(:final error, :final stackTrace), _) ||
      (
        _,
        AsyncError(:final error, :final stackTrace),
      ) => AsyncError<({bool vazio, Resumo resumo})>(error, stackTrace),
      _ => const AsyncLoading<({bool vazio, Resumo resumo})>(),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Avia!'),
        actions: [
          IconButton(
            tooltip: 'Chaves Pix',
            onPressed: () => abrirTela(context, const TelaChaves()),
            icon: const Icon(Icons.pix),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirTela(context, const FormularioBoleto()),
        icon: const Icon(Icons.add),
        label: const Text('Boleto'),
      ),
      body: Carregado(
        valor: dados,
        construir: (dados) {
          if (dados.vazio) return const Vazio('Nenhuma conta cadastrada.');
          final resumo = dados.resumo;
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              _Totais(resumo),
              if (resumo.semPendencias)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nada para resolver nos próximos dias.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ..._secao(context, 'Vencidas', resumo.vencidas),
              ..._secao(context, 'Vencem hoje', resumo.hoje),
              ..._secao(
                context,
                'Próximos $diasProximos dias',
                resumo.proximas,
              ),
              if (resumo.semCodigo.isNotEmpty) ...[
                _Titulo('Falta o código'),
                for (final item in resumo.semCodigo) ItemBoleto(item),
              ],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _secao(BuildContext context, String titulo, Pendencias grupo) =>
      grupo.vazia
      ? const []
      : [
          _Titulo(titulo),
          for (final item in grupo.boletos) ItemBoleto(item),
          for (final item in grupo.cobrancas) ItemCobranca(item),
        ];
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Totais extends StatelessWidget {
  const _Totais(this.resumo);

  final Resumo resumo;

  @override
  Widget build(BuildContext context) {
    final semValor = resumo.boletosSemValor;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            title: const Text('Boletos em aberto'),
            subtitle: semValor == 0
                ? null
                : Text('$semValor sem valor informado'),
            trailing: Text(
              formatarCentavos(resumo.totalBoletos),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            title: const Text('A receber'),
            trailing: Text(
              formatarCentavos(resumo.totalAReceber),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}
