import 'dart:async';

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

  Future<void> testarEm(Duration atraso) => testar();

  Future<bool> notificacoesLiberadas();

  Future<bool> alarmeExatoLiberado();

  Future<void> pedirAlarmeExato();

  Stream<String> get acoes;
}

const _idDeTeste = 1000;
const canalDosAvisos = 'vencimentos_v2';
const _canalId = canalDosAvisos;
const _canalNome = 'Vencimentos e cobranças';
const _canalDescricao = 'Lembretes de boletos e cobranças';
const _acaoDePagar = 'pagar';
const _acaoDePix = 'pix';
const _acaoDeAdiar = 'adiar';

class AvisosDoAparelho implements Avisos {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _preparo = _preparar();
  Future<void> _fila = Future.value();
  final _acoes = StreamController<String>.broadcast();
  String? _pendente;

  @override
  Stream<String> get acoes async* {
    await _preparo;
    final pendente = _pendente;
    _pendente = null;
    if (pendente != null) yield pendente;
    yield* _acoes.stream;
  }

  void _responder(NotificationResponse resposta) {
    final item = _itemDaResposta(resposta);
    if (item != null) _acoes.add(item);
  }

  Future<void> _preparar() async {
    dados_de_fuso.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      fuso.setLocalLocation(fuso.getLocation(local.identifier));
    } on Exception {
      try {
        fuso.setLocalLocation(fuso.getLocation('America/Sao_Paulo'));
      } on Exception {
        fuso.setLocalLocation(fuso.UTC);
      }
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_aviso'),
      ),
      onDidReceiveNotificationResponse: _responder,
    );
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _canalId,
        _canalNome,
        description: _canalDescricao,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      ),
    );
    final abertura = await _plugin.getNotificationAppLaunchDetails();
    final resposta = abertura?.notificationResponse;
    if ((abertura?.didNotificationLaunchApp ?? false) && resposta != null) {
      _pendente = _itemDaResposta(resposta);
    }
  }

  String? _itemDaResposta(NotificationResponse resposta) {
    final item = resposta.payload;
    if (item == null) return null;
    return switch (resposta.actionId) {
      _acaoDePagar => item,
      _acaoDePix => 'pix:$item',
      _acaoDeAdiar => 'adiar:$item',
      _ => null,
    };
  }

  NotificationDetails _detalhes(
    String corpo, {
    String? acao,
    bool pix = false,
  }) => NotificationDetails(
    android: AndroidNotificationDetails(
      _canalId,
      _canalNome,
      channelDescription: _canalDescricao,
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      visibility: NotificationVisibility.private,
      styleInformation: BigTextStyleInformation(corpo),
      actions: [
        if (acao != null && pix)
          const AndroidNotificationAction(
            _acaoDePix,
            'Copiar Pix',
            showsUserInterface: true,
          ),
        if (acao != null)
          AndroidNotificationAction(
            _acaoDePagar,
            acao.startsWith('cobranca') ? 'Recebido' : 'Marcar como pago',
            showsUserInterface: true,
          ),
        // Abre o app para escolher por quanto tempo adiar: o Android só
        // mostra três botões, e assim não depende de código rodando com o app
        // fechado.
        if (acao != null)
          const AndroidNotificationAction(
            _acaoDeAdiar,
            'Adiar',
            showsUserInterface: true,
          ),
      ],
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
  Future<bool> notificacoesLiberadas() async {
    await _preparo;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> alarmeExatoLiberado() async {
    await _preparo;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> pedirAlarmeExato() async {
    await _preparo;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestExactAlarmsPermission();
  }

  Future<AndroidScheduleMode> _modoDeAgendamento() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final exato = await android?.canScheduleExactNotifications() ?? false;
    return exato
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  @override
  Future<void> reagendar(List<Aviso> avisos) => _emOrdem(() async {
    await _plugin.cancelAll();
    final modo = await _modoDeAgendamento();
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
        notificationDetails: _detalhes(
          aviso.corpo,
          acao: aviso.acao,
          pix: aviso.pix,
        ),
        payload: aviso.acao,
        androidScheduleMode: modo,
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

  @override
  Future<void> testarEm(Duration atraso) => _emOrdem(() async {
    const corpo = 'Avia! Aviso em segundo plano funcionando.';
    final modo = await _modoDeAgendamento();
    final quando = fuso.TZDateTime.now(fuso.local).add(atraso);
    await _plugin.zonedSchedule(
      id: _idDeTeste + 1,
      title: 'Avia!',
      body: corpo,
      scheduledDate: quando,
      notificationDetails: _detalhes(corpo),
      androidScheduleMode: modo,
    );
  });
}
