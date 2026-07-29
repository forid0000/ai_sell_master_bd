import 'package:shared_preferences/shared_preferences.dart';

import 'bdapps_service.dart';

/// Stores a verified active subscription session so the user can be auto-routed
/// to the Dashboard on subsequent app launches.
class SessionService {
  static const _kPhone = 'session_phone';
  static const _kStatus = 'session_subscription_status';
  static const _kSubscriberId = 'session_subscriber_id';
  static const _kSavedAt = 'session_saved_at';

  Future<void> saveSession({
    required String phone,
    required String subscriptionStatus,
    required String? subscriberId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPhone, phone);
    await prefs.setString(_kStatus, subscriptionStatus);
    if (subscriberId != null) {
      await prefs.setString(_kSubscriberId, subscriberId);
    } else {
      await prefs.remove(_kSubscriberId);
    }
    await prefs.setString(
      _kSavedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  Future<SessionData?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString(_kPhone);
    final status = prefs.getString(_kStatus);
    if (phone == null || phone.isEmpty || status == null || status.isEmpty) {
      return null;
    }
    final savedAtStr = prefs.getString(_kSavedAt);
    DateTime? savedAt;
    if (savedAtStr != null) {
      try {
        savedAt = DateTime.parse(savedAtStr);
      } catch (_) {
        savedAt = null;
      }
    }
    return SessionData(
      phone: phone,
      subscriptionStatus: status,
      isActive: BdAppsService.isActiveStatus(status),
      subscriberId: prefs.getString(_kSubscriberId),
      savedAt: savedAt,
    );
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPhone);
    await prefs.remove(_kStatus);
    await prefs.remove(_kSubscriberId);
    await prefs.remove(_kSavedAt);
  }
}

class SessionData {
  final String phone;
  final String subscriptionStatus;
  final bool isActive;
  final String? subscriberId;
  final DateTime? savedAt;

  const SessionData({
    required this.phone,
    required this.subscriptionStatus,
    required this.isActive,
    this.subscriberId,
    this.savedAt,
  });
}
