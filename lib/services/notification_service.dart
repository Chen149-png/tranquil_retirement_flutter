import 'dart:io' show Platform;
import 'dart:ui' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/medicine_reminder.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// 初始化通知服务
  Future<void> init() async {
    if (_isInitialized) return;
    tz_data.initializeTimeZones();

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

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
  }

  /// 请求通知权限
  Future<bool> requestPermissions() async {
    if (Platform.isIOS) {
      final ios = _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted = await ios.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return false;
    } else {
      final android = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final granted = await android.requestNotificationsPermission();
        return granted ?? false;
      }
      return true;
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // 点击通知后的处理
  }

  /// 根据 reminder 生成唯一通知 ID
  int _notificationId(MedicineReminder reminder) {
    // 使用 id（若有）和药品名组合确保唯一性
    final raw = '${reminder.id ?? ''}_${reminder.medicineName}';
    return raw.hashCode.abs();
  }

  /// 调度单个提醒的每日通知
  Future<void> scheduleReminder(MedicineReminder reminder) async {
    final notificationId = _notificationId(reminder);

    if (!reminder.isEnabled) {
      await _notifications.cancel(notificationId);
      return;
    }

    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year, now.month, now.day,
      reminder.hour, reminder.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final dosageInfo = reminder.dosageText.isNotEmpty
        ? '（${reminder.dosageText}）'
        : '';
    final noteInfo = reminder.note != null && reminder.note!.isNotEmpty
        ? '，${reminder.note}'
        : '';
    final body = '请服用「${reminder.medicineName}」$dosageInfo$noteInfo，按时服药，祝您健康！';

    await _notifications.zonedSchedule(
      notificationId,
      '用药提醒 ⏰',
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminder',
          '用药提醒',
          channelDescription: '定时提醒您按时服药',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF4CAF50),
          enableVibration: true,
          playSound: true,
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// 取消单个提醒的通知
  Future<void> cancelReminder(MedicineReminder reminder) async {
    final notificationId = _notificationId(reminder);
    await _notifications.cancel(notificationId);
  }

  /// 取消所有通知
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  /// 显示围栏告警通知
  Future<void> showGeofenceAlert(String title, String body) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // 唯一 ID
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'geofence_alert',
          '位置守护',
          channelDescription: '位置围栏进出告警通知',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF2196F3),
          enableVibration: true,
          playSound: true,
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  /// 显示即时通知（如漏服提醒）
  Future<void> showMissedReminder(String medicineName) async {
    await _notifications.show(
      medicineName.hashCode,
      '服药提醒 ⚠️',
      '您还没有服用「$medicineName」，记得尽快补服！',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminder',
          '用药提醒',
          channelDescription: '定时提醒您按时服药',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFFFF9800),
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}
