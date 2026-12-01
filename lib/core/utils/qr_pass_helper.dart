import 'dart:convert';
import 'dart:math';

/// Generates and validates time-windowed QR pass payloads using a member's
/// stored `qrSecret` so screenshots expire automatically.
class QrPassHelper {
  QrPassHelper._();

  static const int windowSeconds = 45;

  /// Generates a random secret assigned when a member account is approved.
  static String generateSecret({int length = 16}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }

  /// Current time bucket index.
  static int currentBucket([DateTime? now]) {
    final seconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    return seconds ~/ windowSeconds;
  }

  /// Remaining seconds before the current QR token rotates.
  static int secondsUntilRotation([DateTime? now]) {
    final seconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    return windowSeconds - (seconds % windowSeconds);
  }

  /// Builds the string encoded inside the member's QR code: `uid|bucket|token`.
  static String buildPayload({
    required String uid,
    required String qrSecret,
    DateTime? now,
  }) {
    final bucket = currentBucket(now);
    final signature = _computeSignature(uid, qrSecret, bucket);
    return '$uid|$bucket|$signature';
  }

  /// Extracts the `uid` from either a raw `uid` or a signed `uid|bucket|token` payload.
  static String? extractUid(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;
    if (!trimmed.contains('|')) return trimmed;
    final parts = trimmed.split('|');
    if (parts.length != 3 || parts[0].isEmpty) return null;
    return parts[0];
  }

  /// Validates a scanned payload against the member's stored [qrSecret].
  /// Accepts the current and previous time bucket to tolerate clock/scan delay.
  static bool verifyPayload({
    required String payload,
    required String uid,
    required String qrSecret,
    DateTime? now,
  }) {
    final parts = payload.trim().split('|');
    if (parts.length != 3) return false;
    if (parts[0] != uid) return false;

    final scannedBucket = int.tryParse(parts[1]);
    if (scannedBucket == null) return false;

    final bucketNow = currentBucket(now);
    if ((bucketNow - scannedBucket).abs() > 1) return false;

    final expected = _computeSignature(uid, qrSecret, scannedBucket);
    return parts[2] == expected;
  }

  static String _computeSignature(String uid, String secret, int bucket) {
    final input = utf8.encode('$uid:$secret:$bucket');
    var hash = 0x811c9dc5;
    for (final byte in input) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0').toUpperCase();
  }
}
