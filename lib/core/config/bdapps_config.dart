/// Central BDApps configuration.
///
/// Change these values in ONE place to retarget the app to a different
/// BDApps account / endpoint. The defaults match the credentials supplied
/// for **AI Sell Master BD**:
///
/// * App ID:     `APP_139335`
/// * App Password: `e94fe05549843927b1ea126fb64c1996`
/// * Backend:    `https://www.bdappsdigitalapps.com/NADB26113/`
///
/// ──────────────────────────────────────────────────────────────────────
/// **HOW TO CHANGE FOR A NEW APP**
/// 1. Update the three constants below.
/// 2. Upload the `backend/*.php` files to your new
///    `https://www.bdappsdigitalapps.com/<NEW_APP_DIR>/` directory.
/// 3. Rebuild the APK with `flutter build apk --release`.
/// ──────────────────────────────────────────────────────────────────────
class BdAppsConfig {
  /// BDApps `applicationId` issued by the BDApps / Robi / Airtel team.
  /// Hard-coded in the backend PHP files — keep in sync when migrating.
  static const String applicationId = 'APP_139335';

  /// BDApps `password` (API key) paired with [applicationId].
  /// Treat this as a secret. Never commit a different value here than the
  /// one used in the backend PHP files.
  static const String applicationPassword =
      'e94fe05549843927b1ea126fb64c1996';

  /// Public backend base URL where the PHP proxy files live.
  /// The Flutter app only ever talks to this URL — never directly to
  /// `developer.bdapps.com`. This keeps the app password server-side only.
  static const String backendBaseUrl =
      'https://www.bdappsdigitalapps.com/NADB26113/';

  /// Convenience: build an absolute URL to a backend PHP script.
  static String endpoint(String script) {
    final base = backendBaseUrl.endsWith('/')
        ? backendBaseUrl.substring(0, backendBaseUrl.length - 1)
        : backendBaseUrl;
    return '$base/$script';
  }
}

/// Mirrors the JSON keys shared with the PHP backend so that the same
/// spelling is used on both sides.
class BdAppsFields {
  static const String userMobile = 'user_mobile';
  static const String otp = 'Otp';
  static const String referenceNo = 'referenceNo';
  static const String applicationId = 'applicationId';
  static const String password = 'password';
  static const String subscriberId = 'subscriberId';
  static const String subscriptionStatus = 'subscriptionStatus';
  static const String statusCode = 'statusCode';
  static const String statusDetail = 'statusDetail';
  static const String version = 'version';
  static const String success = 'success';
  static const String message = 'message';
  static const String action = 'action';
  static const String externalTrxId = 'externalTrxId';
  static const String paymentInstrumentName = 'paymentInstrumentName';
  static const String amount = 'amount';
}