import 'dart:convert';

import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Abstraction over local notifications so the cubit can be unit-tested
/// with a fake and the plugin stays behind one small surface.
///
/// Honest scope: these are on-device local notifications shown when the
/// app itself detects a genuinely new headline (on open / refresh).
/// There is no backend, so there is no server push in the background.
abstract class NotificationService {
  Future<void> initialize({
    void Function(Article article)? onNotificationTap,
  });

  /// Requests the platform notification permission (Android 13+ runtime
  /// permission, iOS alert/badge/sound). Returns whether it is granted.
  Future<bool> requestPermission();

  Future<void> showHeadline({
    required NotificationCategory category,
    required Article article,
  });
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  void Function(Article article)? _onNotificationTap;

  @override
  Future<void> initialize({
    void Function(Article article)? onNotificationTap,
  }) async {
    _onNotificationTap = onNotificationTap ?? _onNotificationTap;
    if (_initialized) return;
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _handleTap,
      );
      _initialized = true;
    } catch (error) {
      debugPrint('LocalNotificationService.initialize failed: $error');
    }
  }

  void _handleTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        _onNotificationTap?.call(
          Article.fromJson(Map<String, dynamic>.from(decoded)),
        );
      }
    } catch (_) {
      // Ignore malformed payloads; the inbox still has the headline.
    }
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final granted = await android.requestNotificationsPermission();
        return granted ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted = await ios.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (error) {
      debugPrint('LocalNotificationService.requestPermission: $error');
    }
    return false;
  }

  @override
  Future<void> showHeadline({
    required NotificationCategory category,
    required Article article,
  }) async {
    await initialize();
    final title = article.title?.trim() ?? '';
    if (title.isEmpty) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        'dlwaqti_headlines',
        'أخبار دلوقتي',
        channelDescription: 'تنبيهات بأحدث العناوين من أخبار دلوقتي',
        importance: Importance.high,
        priority: Priority.high,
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
      await _plugin.show(
        _notificationId(article.bookmarkKey),
        'عاجل • ${category.label}',
        title,
        details,
        payload: jsonEncode(article.toJson()),
      );
    } catch (error) {
      debugPrint('LocalNotificationService.showHeadline failed: $error');
    }
  }

  static int _notificationId(String key) {
    var hash = 0;
    for (final unit in key.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return hash;
  }
}
