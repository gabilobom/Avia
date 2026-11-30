import 'package:home_widget/home_widget.dart';

abstract interface class WidgetDaTela {
  Future<void> atualizar({required String titulo, required String detalhe});
}

class WidgetDoAndroid implements WidgetDaTela {
  @override
  Future<void> atualizar({
    required String titulo,
    required String detalhe,
  }) async {
    await HomeWidget.saveWidgetData<String>('titulo', titulo);
    await HomeWidget.saveWidgetData<String>('detalhe', detalhe);
    await HomeWidget.updateWidget(
      qualifiedAndroidName: 'app.avia.pessoal.AviaWidget',
    );
  }
}
