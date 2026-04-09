import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);

    await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    _isInitialized = true;
  }

  Future<void> showLeaseCreated({
    required String propertyTitle,
    required String startDate,
    required String endDate,
  }) async {
    await _show(
      id: 1001,
      title: 'Договор создан',
      body:
          'Договор аренды "$propertyTitle" создан и отправлен на рассмотрение.\n'
          'Период: $startDate — $endDate',
    );
  }

  Future<void> showLeaseAccepted({
    required String propertyTitle,
  }) async {
    await _show(
      id: 1002,
      title: 'Договор принят',
      body:
          'Арендодатель принял договор аренды "$propertyTitle". '
          'Теперь вы можете скачать PDF договор.',
    );
  }

  Future<void> showLeaseRejected({
    required String propertyTitle,
  }) async {
    await _show(
      id: 1003,
      title: 'Договор отклонён',
      body:
          'Арендодатель отклонил договор аренды "$propertyTitle". '
          'Свяжитесь с арендодателем для уточнения деталей.',
    );
  }

  Future<void> showLeaseTerminated({
    required String propertyTitle,
  }) async {
    await _show(
      id: 1004,
      title: 'Договор завершён',
      body: 'Договор аренды "$propertyTitle" был завершён.',
    );
  }

  Future<void> showNewLeaseRequest({
    required String tenantName,
    required String propertyTitle,
  }) async {
    await _show(
      id: 1005,
      title: 'Новый запрос на аренду',
      body:
          '$tenantName хочет арендовать "$propertyTitle". '
          'Проверьте и подтвердите договор.',
    );
  }

  Future<void> _show({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_isInitialized) {
      await init();
    }

    const androidDetails = AndroidNotificationDetails(
      'lease_notifications',
      'Договоры аренды',
      channelDescription: 'Уведомления о статусе договоров аренды',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details);
  }
}
