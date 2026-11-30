import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as dados_de_fuso;
import 'package:timezone/timezone.dart' as fuso;

import '../dominio/avisos.dart';

abstract interface class Avisos {
  Future<bool> pedirPermissao();

  Future<void> reagendar(List<Aviso> avisos);

  Future<void> cancelar();

  Future<void> testar();
}

const _idDeTeste = 1000;

class AvisosDoAparelho implements Avisos {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _preparo = _preparar();
  Future<void> _fila = Future.value();

  Future<void> _preparar() async {
    dados_de_fuso.initializeTimeZones();
    final local = await FlutterTimezone.getLocalTimezone();
    fuso.setLocalLocation(fuso.getLocation(local.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_aviso'),
      ),
    );
  }

  NotificationDetails _detalhes(String corpo) => NotificationDetails(
    android: AndroidNotificationDetails(
      'vencimentos',
      'Vencimentos e cobranças',
      channelDescription: 'Lembretes de boletos e cobranças',
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.private,
      styleInformation: BigTextStyleInformation(corpo),
    ),
  );

  Future<void> _emOrdem(Future<void> Function() tarefa) {
    final proxima = _fila.catchError((_) {}).then((_) async {
      await _preparo;
      await tarefa();
    });
    _fila = proxima;
    return proxima;
  }

  @override
  Future<bool> pedirPermissao() async {
    await _preparo;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> reagendar(List<Aviso> avisos) => _emOrdem(() async {
    await _plugin.cancelAll();
    for (final aviso in avisos) {
      final quando = fuso.TZDateTime(
        fuso.local,
        aviso.quando.year,
        aviso.quando.month,
        aviso.quando.day,
        aviso.quando.hour,
        aviso.quando.minute,
      );
      if (!quando.isAfter(fuso.TZDateTime.now(fuso.local))) continue;
      await _plugin.zonedSchedule(
        id: aviso.id,
        title: aviso.titulo,
        body: aviso.corpo,
        scheduledDate: quando,
        notificationDetails: _detalhes(aviso.corpo),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  });

  @override
  Future<void> cancelar() => _emOrdem(_plugin.cancelAll);

  @override
  Future<void> testar() => _emOrdem(() async {
    const corpo = 'Avia! Se você está lendo isto, os avisos funcionam.';
    await _plugin.show(
      id: _idDeTeste,
      title: 'Avia!',
      body: corpo,
      notificationDetails: _detalhes(corpo),
    );
  });
}
