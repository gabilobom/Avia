import 'package:home_widget/home_widget.dart';

abstract interface class WidgetDaTela {
  Future<void> atualizar({required String titulo, required String detalhe});

  /// Um evento a cada toque em "+ Gasto", inclusive o que abriu o app.
  Stream<void> get pedidosDeGasto;

  /// Abre o pedido do Android para pôr o widget na tela inicial. Falso quando
  /// a tela inicial do celular não aceita esse pedido.
  Future<bool> fixar();
}

/// Mesmo endereço usado no botão, em AviaWidget.kt.
bool _ehGasto(Uri? uri) => uri?.scheme == 'avia' && uri?.host == 'gasto';

const _provedor = 'app.avia.pessoal.AviaWidget';

class WidgetDoAndroid implements WidgetDaTela {
  // Trocar de conta recria a tela principal, mas o toque que abriu o app
  // continua na activity: só vale uma vez.
  bool _leuAbertura = false;

  @override
  Stream<void> get pedidosDeGasto async* {
    if (!_leuAbertura) {
      _leuAbertura = true;
      if (_ehGasto(await HomeWidget.initiallyLaunchedFromHomeWidget())) {
        yield null;
      }
    }
    yield* HomeWidget.widgetClicked.where(_ehGasto);
  }

  @override
  Future<void> atualizar({
    required String titulo,
    required String detalhe,
  }) async {
    await HomeWidget.saveWidgetData<String>('titulo', titulo);
    await HomeWidget.saveWidgetData<String>('detalhe', detalhe);
    await HomeWidget.updateWidget(qualifiedAndroidName: _provedor);
  }

  @override
  Future<bool> fixar() async {
    if (await HomeWidget.isRequestPinWidgetSupported() != true) return false;
    await HomeWidget.requestPinWidget(qualifiedAndroidName: _provedor);
    return true;
  }
}
