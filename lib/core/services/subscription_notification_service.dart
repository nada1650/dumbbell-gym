import 'package:dumbel_gym/core/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum ReminderDecisionKind {
  none,
  scheduleFuture,
  showImmediate,
}

class ReminderDecision {
  const ReminderDecision._({
    required this.kind,
    this.scheduledAt,
    this.title = '',
    this.body = '',
  });

  const ReminderDecision.none() : this._(kind: ReminderDecisionKind.none);

  const ReminderDecision.scheduleFuture({
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) : this._(
          kind: ReminderDecisionKind.scheduleFuture,
          scheduledAt: scheduledAt,
          title: title,
          body: body,
        );

  const ReminderDecision.showImmediate({
    required String title,
    required String body,
  }) : this._(
          kind: ReminderDecisionKind.showImmediate,
          title: title,
          body: body,
        );

  final ReminderDecisionKind kind;
  final DateTime? scheduledAt;
  final String title;
  final String body;
}

/// Manages local scheduled notifications reminding members 3 days before expiry.
class SubscriptionNotificationService {
  SubscriptionNotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static final SubscriptionNotificationService instance =
      SubscriptionNotificationService();

  static const int _expiryNotificationId = 3003;
  static const String _channelId = 'subscription_expiry_channel';
  static const String _channelName = 'تنبيهات انتهاء الاشتراك';
  static const String _channelDescription =
      'تنبيه قبل انتهاء اشتراك الجيم بـ 3 أيام';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  String? _lastImmediateSubscriptionId;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      tz_data.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );

      await _plugin.initialize(settings: settings);

      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }

      _initialized = true;
    } catch (e) {
      debugPrint('Notification service init skipped: $e');
    }
  }

  /// Evaluates what reminder action should be taken for [subscription] at [now].
  static ReminderDecision evaluateReminder(
    CurrentSubscriptionSummary? subscription, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    if (subscription == null ||
        subscription.status != SubscriptionStatus.active ||
        !subscription.endDate.isAfter(current)) {
      return const ReminderDecision.none();
    }

    final threeDaysBefore =
        subscription.endDate.subtract(const Duration(days: 3));
    if (threeDaysBefore.isAfter(current)) {
      final morningReminder = DateTime(
        threeDaysBefore.year,
        threeDaysBefore.month,
        threeDaysBefore.day,
        10,
      );
      final target =
          morningReminder.isAfter(current) ? morningReminder : threeDaysBefore;

      return ReminderDecision.scheduleFuture(
        scheduledAt: target,
        title: 'تنبيه قرب انتهاء الاشتراك',
        body:
            'اشتراكك (${subscription.planName}) هينتهي خلال 3 أيام. جدد اشتراكك في الاستقبال قبل الانتهاء.',
      );
    }

    final remainingDays = subscription.endDate.difference(current).inDays;
    final daysText = remainingDays <= 0
        ? 'النهارده آخر يوم'
        : (remainingDays == 1
            ? 'باقي يوم واحد'
            : 'باقي $remainingDays أيام');

    return ReminderDecision.showImmediate(
      title: 'اشتراكك قرب ينتهي!',
      body:
          '$daysText على انتهاء باقة (${subscription.planName}). تواصل مع الاستقبال للتجديد.',
    );
  }

  Future<void> syncExpiryReminder(
    CurrentSubscriptionSummary? subscription,
  ) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;

    try {
      await _plugin.cancel(id: _expiryNotificationId);
      final decision = evaluateReminder(subscription);

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

      switch (decision.kind) {
        case ReminderDecisionKind.none:
          _lastImmediateSubscriptionId = null;
        case ReminderDecisionKind.scheduleFuture:
          _lastImmediateSubscriptionId = null;
          final scheduled = tz.TZDateTime.from(decision.scheduledAt!, tz.local);
          await _plugin.zonedSchedule(
            id: _expiryNotificationId,
            scheduledDate: scheduled,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: decision.title,
            body: decision.body,
          );
        case ReminderDecisionKind.showImmediate:
          final subId = subscription?.subscriptionId ?? '';
          if (_lastImmediateSubscriptionId == subId) return;
          _lastImmediateSubscriptionId = subId;
          await _plugin.show(
            id: _expiryNotificationId,
            title: decision.title,
            body: decision.body,
            notificationDetails: details,
          );
      }
    } catch (e) {
      debugPrint('Failed to sync expiry notification: $e');
    }
  }
}
