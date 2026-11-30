import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/extras.dart';
import '../../app/provedores.dart';
import '../../app/rotina.dart';
import '../comum/componentes.dart';

const tolerancia = Duration(seconds: 30);

class GuardaDeBloqueio extends ConsumerStatefulWidget {
  const GuardaDeBloqueio({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<GuardaDeBloqueio> createState() => _GuardaDeBloqueioState();
}

class _GuardaDeBloqueioState extends ConsumerState<GuardaDeBloqueio> {
  late final AppLifecycleListener _cicloDeVida;
  DateTime? _saiuEm;
  bool _liberado = false;
  bool _pedindo = false;

  @override
  void initState() {
    super.initState();
    _cicloDeVida = AppLifecycleListener(
      onHide: () => _saiuEm ??= ref.read(agoraProvider)(),
      onShow: () {
        final saiu = _saiuEm;
        _saiuEm = null;
        if (saiu == null || _pedindo) return;
        if (ref.read(agoraProvider)().difference(saiu) < tolerancia) return;
        setState(() => _liberado = false);
        if (ref.read(bloqueioLigadoProvider).value ?? false) {
          unawaited(_destravar());
        }
      },
    );
    ref.listenManual(bloqueioLigadoProvider, (anterior, atual) {
      final ligado = atual.value;
      if (ligado == null) return;
      unawaited(
        ref
            .read(aparelhoProvider)
            .ocultarNaPrevia(ligado)
            .catchError((Object _) {}),
      );
      if (anterior?.value == null) {
        if (ligado) unawaited(_destravar());
      } else if (ligado) {
        _liberado = true;
      }
    }, fireImmediately: true);
  }

  Future<void> _destravar() async {
    if (_pedindo) return;
    _pedindo = true;
    final liberado = await ref.read(bloqueioProvider).autenticar();
    _pedindo = false;
    if (mounted && liberado) setState(() => _liberado = true);
  }

  @override
  void dispose() {
    _cicloDeVida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferencia = ref.watch(bloqueioLigadoProvider);
    final logado = ref.watch(sessaoProvider).value != null;
    final travado =
        logado &&
        (preferencia.isLoading || (preferencia.value ?? false) && !_liberado);
    return Stack(
      children: [
        Offstage(offstage: travado, child: widget.child),
        if (travado)
          Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  const LogoAvia(altura: 80),
                  FilledButton.icon(
                    onPressed: _destravar,
                    icon: const Icon(Icons.lock_open),
                    label: const Text('Desbloquear'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
