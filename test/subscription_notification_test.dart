import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/services/subscription_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionNotificationService.evaluateReminder', () {
    test('returns none when subscription is null or expired', () {
      final now = DateTime(2026, 12, 1, 12, 0);
      expect(
        SubscriptionNotificationService.evaluateReminder(null, now: now).kind,
        ReminderDecisionKind.none,
      );

      final expired = CurrentSubscriptionSummary(
        subscriptionId: 's1',
        planName: 'شهري',
        status: SubscriptionStatus.active,
        startDate: now.subtract(const Duration(days: 31)),
        endDate: now.subtract(const Duration(days: 1)),
      );
      expect(
        SubscriptionNotificationService.evaluateReminder(expired, now: now)
            .kind,
        ReminderDecisionKind.none,
      );
    });

    test('schedules future notification 3 days before endDate at 10 AM', () {
      final now = DateTime(2026, 12, 1, 12, 0);
      final sub = CurrentSubscriptionSummary(
        subscriptionId: 's2',
        planName: '3 شهور',
        status: SubscriptionStatus.active,
        startDate: now,
        endDate: DateTime(2026, 12, 20, 18, 0),
      );

      final decision =
          SubscriptionNotificationService.evaluateReminder(sub, now: now);

      expect(decision.kind, ReminderDecisionKind.scheduleFuture);
      expect(decision.scheduledAt, DateTime(2026, 12, 17, 10, 0));
      expect(decision.body, contains('3 شهور'));
    });

    test('triggers immediate reminder when 3 days or less remain', () {
      final now = DateTime(2026, 12, 1, 12, 0);
      final sub = CurrentSubscriptionSummary(
        subscriptionId: 's3',
        planName: 'شهري',
        status: SubscriptionStatus.active,
        startDate: now.subtract(const Duration(days: 28)),
        endDate: now.add(const Duration(days: 2, hours: 3)),
      );

      final decision =
          SubscriptionNotificationService.evaluateReminder(sub, now: now);

      expect(decision.kind, ReminderDecisionKind.showImmediate);
      expect(decision.body, contains('باقي 2 أيام'));
    });
  });
}
