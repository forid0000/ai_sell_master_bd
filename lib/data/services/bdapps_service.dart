import 'package:dio/dio.dart';

import '../../core/config/bdapps_config.dart';

/// BDApps subscription service.
///
/// Talks to the PHP backend hosted at `BdAppsConfig.backendBaseUrl` (default
/// `https://www.bdappsdigitalapps.com/NADB26113/`). See `backend/` for the
/// actual PHP scripts the app calls.
///
/// Per the spec, the following statuses are treated as ACTIVE:
///   * REGISTERED
///   * INITIAL CHARGING PENDING
class BdAppsService {
  static String get baseUrl => BdAppsConfig.backendBaseUrl;

  final Dio _dio;

  BdAppsService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 20),
                sendTimeout: const Duration(seconds: 20),
                headers: {'Content-Type': 'application/json'},
                responseType: ResponseType.json,
              ),
            );

  /// Both REGISTERED and INITIAL CHARGING PENDING are considered active.
  static bool isActiveStatus(String? status) {
    if (status == null) return false;
    final normalized = status.trim().toUpperCase();
    return normalized == 'REGISTERED' ||
        normalized == 'INITIAL CHARGING PENDING';
  }

  /// Normalize a Bangladeshi mobile number to 01XXXXXXXXX form.
  static String normalizePhone(String raw) {
    String digits = raw.replaceAll(RegExp(r'\D+'), '');
    if (digits.startsWith('880') && digits.length == 13) {
      return '0${digits.substring(3)}';
    }
    if (digits.startsWith('88') && digits.length == 12) {
      return '0${digits.substring(2)}';
    }
    // Handle cases where user might have omitted leading zero
    if (digits.length == 10 && (digits.startsWith('13') || digits.startsWith('14') || 
        digits.startsWith('15') || digits.startsWith('16') || digits.startsWith('17') || 
        digits.startsWith('18') || digits.startsWith('19'))) {
      return '0$digits';
    }
    return digits;
  }

  /// Calls check_subscription.php.
  Future<CheckSubscriptionResult> checkSubscription(String phone) async {
    try {
      final res = await _dio.post(
        'check_subscription.php',
        data: {'user_mobile': normalizePhone(phone)},
      );
      return CheckSubscriptionResult.fromJson(
        res.data is Map ? res.data as Map<String, dynamic> : <String, dynamic>{},
      );
    } on DioException catch (e) {
      throw BdAppsException.fromDio(e);
    } catch (e) {
      throw BdAppsException('Unexpected error: ${e.toString()}');
    }
  }

  /// Calls send_otp.php.
  Future<SendOtpResult> sendOtp(String phone) async {
    try {
      final res = await _dio.post(
        'send_otp.php',
        data: {'user_mobile': normalizePhone(phone)},
      );
      final data = res.data is Map
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      return SendOtpResult.fromJson(data);
    } on DioException catch (e) {
      throw BdAppsException.fromDio(e);
    } catch (e) {
      throw BdAppsException('Unexpected error: ${e.toString()}');
    }
  }

  /// Calls verify_otp.php.
  Future<VerifyOtpResult> verifyOtp({
    required String phone,
    required String referenceNo,
    required String otp,
  }) async {
    try {
      final res = await _dio.post(
        'verify_otp.php',
        data: {
          'Otp': otp,
          'referenceNo': referenceNo,
          'user_mobile': normalizePhone(phone),
        },
      );
      final data = res.data is Map
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      return VerifyOtpResult.fromJson(data);
    } on DioException catch (e) {
      throw BdAppsException.fromDio(e);
    } catch (e) {
      throw BdAppsException('Unexpected error: ${e.toString()}');
    }
  }

  /// Calls unsubscribe.php which posts action=0 to
  /// https://developer.bdapps.com/subscription/send. On success the user is
  /// unsubscribed at the carrier and the local session should be cleared.
  Future<UnsubscribeResult> unsubscribe(String phone) async {
    try {
      final res = await _dio.post(
        'unsubscribe.php',
        data: {'user_mobile': normalizePhone(phone)},
      );
      final data = res.data is Map
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      return UnsubscribeResult.fromJson(data);
    } on DioException catch (e) {
      throw BdAppsException.fromDio(e);
    } catch (e) {
      throw BdAppsException('Unexpected error: ${e.toString()}');
    }
  }
}

class CheckSubscriptionResult {
  final String subscriptionStatus;
  final bool isSubscribed;
  final bool isActive;
  final String? statusCode;
  final String? statusDetail;
  final String? version;
  final String? subscriberId;

  CheckSubscriptionResult({
    required this.subscriptionStatus,
    required this.isSubscribed,
    required this.isActive,
    this.statusCode,
    this.statusDetail,
    this.version,
    this.subscriberId,
  });

  factory CheckSubscriptionResult.fromJson(Map<String, dynamic> json) {
    final status = (json['subscriptionStatus'] ?? '').toString();
    final isSub = json['isSubscribed'] == true ||
        status.trim().toUpperCase() == 'REGISTERED';
    return CheckSubscriptionResult(
      subscriptionStatus: status,
      isSubscribed: isSub,
      isActive: BdAppsService.isActiveStatus(status),
      statusCode: json['statusCode']?.toString(),
      statusDetail: json['statusDetail']?.toString(),
      version: json['version']?.toString(),
      subscriberId: json['subscriberId']?.toString(),
    );
  }
}

class SendOtpResult {
  final bool success;
  final String? referenceNo;
  final String? statusCode;
  final String? statusDetail;
  final String? version;
  final String? message;

  SendOtpResult({
    required this.success,
    this.referenceNo,
    this.statusCode,
    this.statusDetail,
    this.version,
    this.message,
  });

  factory SendOtpResult.fromJson(Map<String, dynamic> json) {
    final ref = json['referenceNo']?.toString().trim();
    return SendOtpResult(
      success: (json['success'] == true) && (ref != null && ref.isNotEmpty),
      referenceNo: (ref != null && ref.isNotEmpty) ? ref : null,
      statusCode: json['statusCode']?.toString(),
      statusDetail: json['statusDetail']?.toString(),
      version: json['version']?.toString(),
      message: json['message']?.toString(),
    );
  }
}

class UnsubscribeResult {
  final bool success;
  final String subscriptionStatus;
  final bool isActive;
  final String? statusCode;
  final String? statusDetail;
  final String? subscriberId;
  final String? version;
  final String? message;

  UnsubscribeResult({
    required this.success,
    required this.subscriptionStatus,
    required this.isActive,
    this.statusCode,
    this.statusDetail,
    this.subscriberId,
    this.version,
    this.message,
  });

  factory UnsubscribeResult.fromJson(Map<String, dynamic> json) {
    final status = (json['subscriptionStatus'] ?? '').toString();
    final statusUpper = status.trim().toUpperCase();
    final successFlag = json['success'] == true ||
        statusUpper == 'UNREGISTERED' ||
        ((json['statusCode']?.toString() ?? '').toUpperCase() == 'S1000');
    return UnsubscribeResult(
      success: successFlag,
      subscriptionStatus: status,
      isActive: BdAppsService.isActiveStatus(status),
      statusCode: json['statusCode']?.toString(),
      statusDetail: json['statusDetail']?.toString(),
      subscriberId: json['subscriberId']?.toString(),
      version: json['version']?.toString(),
      message: json['message']?.toString() ?? json['error']?.toString(),
    );
  }
}

class VerifyOtpResult {
  final String subscriptionStatus;
  final bool isActive;
  final String? statusCode;
  final String? statusDetail;
  final String? subscriberId;
  final String? version;

  VerifyOtpResult({
    required this.subscriptionStatus,
    required this.isActive,
    this.statusCode,
    this.statusDetail,
    this.subscriberId,
    this.version,
  });

  factory VerifyOtpResult.fromJson(Map<String, dynamic> json) {
    final status = (json['subscriptionStatus'] ?? '').toString();
    return VerifyOtpResult(
      subscriptionStatus: status,
      isActive: BdAppsService.isActiveStatus(status),
      statusCode: json['statusCode']?.toString(),
      statusDetail: json['statusDetail']?.toString(),
      subscriberId: json['subscriberId']?.toString(),
      version: json['version']?.toString(),
    );
  }
}

class BdAppsException implements Exception {
  final String message;
  BdAppsException(this.message);

  factory BdAppsException.fromDio(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      String message = 'Server error (HTTP ${e.response?.statusCode ?? '?'}).';
      if (data is Map) {
        final m = data['message'] ?? data['statusDetail'] ?? data['error'];
        if (m != null) message = m.toString();
      }
      return BdAppsException(message);
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return BdAppsException('Network timeout. Please try again.');
    }
    if (e.type == DioExceptionType.connectionError) {
      return BdAppsException(
          'No internet connection. Please check your network.');
    }
    return BdAppsException(e.message ?? 'Unexpected network error.');
  }

  @override
  String toString() => message;
}
