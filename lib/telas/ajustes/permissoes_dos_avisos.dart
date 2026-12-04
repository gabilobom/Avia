import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/provedores.dart';
import '../../app/rotina.dart';
import '../../servicos/aparelho.dart';
import '../../servicos/avisos.dart';

class _Estado {
  const _Estado({
    required this.notificacoes,
    required this.alarmeExato,
    required this.aparelho,
  });

  final bool notificacoes;
  final bool alarmeExato;
  final EstadoDosAvisos aparelho;
}

class PermissoesDosAvisos extends ConsumerStatefulWidget {
  const PermissoesDosAvisos({super.key});

  @override
  ConsumerState<PermissoesDosAvisos> createState() =>
      _PermissoesDosAvisosState();
}

class _PermissoesDosAvisosState extends ConsumerState<PermissoesDosAvisos> {
  late final AppLifecycleListener _ciclo;
  _Estado? _estado;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: _carregar);
    _carregar();
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final avisos = ref.read(avisosProvider);
      final estado = _Estado(
        notificacoes: await avisos.notificacoesLiberadas(),
        alarmeExato: await avisos.alarmeExatoLiberado(),
        aparelho: await ref.read(aparelhoProvider).estadoDosAvisos(),
      );
      if (mounted) setState(() => _estado = estado);
    } on Exception {
      if (mounted) setState(() => _estado = null);
    }
  }

  Future<void> _agir(Future<void> Function() acao) async {
    await acao();
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final estado = _estado;
    if (estado == null) return const SizedBox.shrink();
    final avisos = ref.read(avisosProvider);
    final aparelho = ref.read(aparelhoProvider);
    final linhas = [
      _Linha(
        ok: estado.notificacoes,
        titulo: 'Notificações',
        ok_: 'Liberadas',
        problema: 'Bloqueadas: nada chega',
        acao: 'Permitir',
        aoTocar: () => _agir(avisos.pedirPermissao),
      ),
      _Linha(
        ok: !estado.aparelho.naoPerturbe,
        titulo: 'Não perturbe',
        ok_: 'Desligado',
        problema: 'Ligado: o pop-up pode ser escondido',
        acao: 'Liberar o Avia!',
        aoTocar: () => _agir(() => aparelho.abrirCanalDeAvisos(canalDosAvisos)),
      ),
      _Linha(
        ok: estado.alarmeExato,
        titulo: 'Avisar na hora certa',
        ok_: 'Liberado',
        problema: 'Sem isso o aviso pode atrasar até 1 hora',
        acao: 'Liberar',
        aoTocar: () => _agir(avisos.pedirAlarmeExato),
      ),
      _Linha(
        ok: estado.aparelho.bateriaLivre,
        titulo: 'Economia de bateria',
        ok_: 'Sem restrição',
        problema: 'O celular pode segurar os avisos',
        acao: 'Ajustar',
        aoTocar: () => _agir(aparelho.abrirAjusteDeBateria),
      ),
    ];
    return Column(children: linhas);
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.ok,
    required this.titulo,
    required this.ok_,
    required this.problema,
    required this.acao,
    required this.aoTocar,
  });

  final bool ok;
  final String titulo;
  final String ok_;
  final String problema;
  final String acao;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        ok ? Icons.check_circle : Icons.warning_amber,
        color: ok ? cores.primary : cores.error,
      ),
      title: Text(titulo),
      subtitle: Text(ok ? ok_ : problema),
      trailing: ok
          ? null
          : OutlinedButton(onPressed: aoTocar, child: Text(acao)),
    );
  }
}
