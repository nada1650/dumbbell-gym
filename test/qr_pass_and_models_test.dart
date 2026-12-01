import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/utils/qr_pass_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QrPassHelper', () {
    test('builds and verifies valid payload within time window', () {
      const uid = 'member_123';
      final secret = QrPassHelper.generateSecret();
      final now = DateTime.utc(2026, 12, 1, 12, 0, 0);

      final payload = QrPassHelper.buildPayload(
        uid: uid,
        qrSecret: secret,
        now: now,
      );

      expect(QrPassHelper.extractUid(payload), uid);
      expect(
        QrPassHelper.verifyPayload(
          payload: payload,
          uid: uid,
          qrSecret: secret,
          now: now.add(const Duration(seconds: 20)),
        ),
        isTrue,
      );
    });

    test('rejects expired or tampered payloads', () {
      const uid = 'member_123';
      const secret = 'SECRETKEY1234567';
      final issuedAt = DateTime.utc(2026, 12, 1, 12, 0, 0);

      final payload = QrPassHelper.buildPayload(
        uid: uid,
        qrSecret: secret,
        now: issuedAt,
      );

      expect(
        QrPassHelper.verifyPayload(
          payload: payload,
          uid: uid,
          qrSecret: secret,
          now: issuedAt.add(const Duration(minutes: 3)),
        ),
        isFalse,
      );

      expect(
        QrPassHelper.verifyPayload(
          payload: '${payload}X',
          uid: uid,
          qrSecret: secret,
          now: issuedAt,
        ),
        isFalse,
      );
    });
  });

  group('Core models', () {
    test('UserModel parses role, status, and subscription summary', () {
      final now = DateTime.now();
      final user = UserModel.fromMap({
        'uid': 'u1',
        'name': 'Ahmed',
        'phone': '+201000000000',
        'role': 'receptionist',
        'accountStatus': 'active',
        'branchId': 'main_branch',
        'createdAt': now,
        'currentSubscription': {
          'subscriptionId': 's1',
          'planName': '3 Months',
          'status': 'active',
          'startDate': now.subtract(const Duration(days: 5)),
          'endDate': now.add(const Duration(days: 25)),
        },
      });

      expect(user.role, UserRole.receptionist);
      expect(user.accountStatus, AccountStatus.active);
      expect(user.currentSubscription?.isActiveNow, isTrue);
      expect(user.currentSubscription?.daysRemaining, greaterThanOrEqualTo(24));
    });

    test('BodyMetricModel computes BMI correctly', () {
      final metric = BodyMetricModel(
        id: 'm1',
        weightKg: 80,
        heightCm: 200,
        recordedAt: DateTime.now(),
      );

      expect(metric.bmi, closeTo(20.0, 0.01));
    });
  });
}
