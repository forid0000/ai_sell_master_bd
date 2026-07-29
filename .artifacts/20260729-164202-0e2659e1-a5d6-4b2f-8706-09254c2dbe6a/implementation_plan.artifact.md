# Fix Phone Number Validation and Add Subscription Management

The user is experiencing an "Invalid mobile number format" error during login. This error originates from the backend PHP scripts due to a mismatch in phone number normalization between the Flutter app and the server. Additionally, the user wants a smooth flow to the OTP page and the ability to subscribe/unsubscribe within the app.

## User Review Required

> [!IMPORTANT]
> The phone number normalization will be standardized to the 11-digit `01XXXXXXXXX` format for all internal app logic and API requests to the PHP backend. The backend will handle the conversion to the `tel:880...` format required by BDApps.

## Proposed Changes

### Core Logic & Services

#### [bdapps_service.dart](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/lib/data/services/bdapps_service.dart)

- Update `normalizePhone` to return the 11-digit `01XXXXXXXXX` format instead of `tel:8801XXXXXXXXX`. This ensures consistency with the UI validation and what the PHP backend expects.

```dart
  static String normalizePhone(String raw) {
    String digits = raw.replaceAll(RegExp(r'\D+'), '');
    if (digits.startsWith('880') && digits.length == 13) {
      digits = '0' + digits.substring(3);
    } else if (digits.startsWith('88') && digits.length == 12) {
      digits = '0' + digits.substring(2);
    } else if (digits.length == 10 && digits.startsWith('1')) {
      digits = '0' + digits;
    }
    return digits;
  }
```

---

### Authentication Screens

#### [number_verify.dart](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/lib/presentation/screens/auth/login/number_verify.dart)

- Update `_submit` to use the 11-digit regex `^01[3-9][0-9]{8}$`.
- Simplify `_cleanAndNormalize` to rely on the updated `BdAppsService.normalizePhone`.

#### [subscription_verify.dart](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/lib/presentation/screens/auth/login/subscription_verify.dart)

- Fix the `_continue` function and `validator` which were previously failing due to the `tel:` prefix mismatch.
- Ensure it uses the consistent 11-digit regex.

#### [otp_verify.dart](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/lib/presentation/screens/auth/login/otp_verify.dart)

- Update the display text to properly format the phone number (since it's now just digits).

---

### Backend (PHP)

#### [check_subscription.php](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/backend/check_subscription.php)
#### [send_otp.php](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/backend/send_otp.php)
#### [verify_otp.php](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/backend/verify_otp.php)
#### [unsubscribe.php](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/backend/unsubscribe.php)

- Ensure all PHP scripts use the same robust normalization logic.
- Add better error reporting if validation fails.

---

### Profile & Subscription Management

#### [profile_screen.dart](file:///C:/Users/DEll/AndroidStudioProjects/Sell_Master_BD/lib/presentation/screens/profile/profile_screen.dart)

- Add an "Unsubscribe" option under "My Subscription" or as a separate tile.
- Show a confirmation dialog before unsubscribing.

---

## Verification Plan

### Automated Tests
- Run `flutter test test/widget_test.dart` to verify `normalizePhone` logic.
- I will update the tests to match the new 11-digit normalization.

### Manual Verification
- I will use `adb shell input` to simulate entering a phone number and clicking "Continue".
- I will verify that the app navigates to the OTP screen (or shows an error if the backend is unreachable/unhappy, but the format error should be gone).
- Since I don't have a real Robi/Airtel SIM or access to the BDApps API in this environment, I will rely on the fact that the "Invalid mobile number format" error is specifically a local validation error in PHP that we are fixing.
