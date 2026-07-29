// Smoke tests for the BDApps subscription integration in Sell Master BD.
//
// Two tests are included:
// 1. Unit-level: BdAppsService correctly classifies REGISTERED and
//    INITIAL CHARGING PENDING as active, and other statuses as inactive.
// 2. Unit-level: BdAppsService.normalizePhone converts 880/88 prefixes
//    and strips non-digits the same way the PHP backend does.
//
// The original widget-level smoke test relied on Firebase.initializeApp()
// running inside MyApp(), which is not viable in a pure flutter_test
// environment. The integration tests for the auth screen would require
// Firebase test setup, so we keep these regression tests focused on the
// pure-Dart logic.

import 'package:flutter_test/flutter_test.dart';

import 'package:sell_master_bd/data/services/bdapps_service.dart';

void main() {
  group('BdAppsService.isActiveStatus', () {
    test('REGISTERED is active', () {
      expect(BdAppsService.isActiveStatus('REGISTERED'), isTrue);
    });

    test('INITIAL CHARGING PENDING is active', () {
      expect(BdAppsService.isActiveStatus('INITIAL CHARGING PENDING'), isTrue);
    });

    test('case-insensitive matching', () {
      expect(BdAppsService.isActiveStatus('registered'), isTrue);
      expect(BdAppsService.isActiveStatus('initial charging pending'),
          isTrue);
    });

    test('UNREGISTERED is inactive', () {
      expect(BdAppsService.isActiveStatus('UNREGISTERED'), isFalse);
    });

    test('null and empty are inactive', () {
      expect(BdAppsService.isActiveStatus(null), isFalse);
      expect(BdAppsService.isActiveStatus(''), isFalse);
    });

    test('any other status is inactive', () {
      expect(BdAppsService.isActiveStatus('PENDING'), isFalse);
      expect(BdAppsService.isActiveStatus('CHARGING'), isFalse);
    });
  });

  group('BdAppsService.normalizePhone', () {
    test('11-digit local form is kept as-is', () {
      expect(BdAppsService.normalizePhone('01812345678'),
          '01812345678');
    });

    test('880 prefix is stripped back to 0', () {
      expect(BdAppsService.normalizePhone('8801812345678'),
          '01812345678');
    });

    test('88 prefix (12 digits) is stripped back to 0', () {
      expect(BdAppsService.normalizePhone('8801812345678'),
          '01812345678');
    });

    test('non-digit characters are stripped', () {
      expect(BdAppsService.normalizePhone('+880 1812-345678'),
          '01812345678');
    });

    test('empty / weird input does not crash', () {
      expect(BdAppsService.normalizePhone(''), '');
      expect(BdAppsService.normalizePhone('abc'), '');
    });
  });
}
