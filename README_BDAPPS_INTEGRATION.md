# BDApps Backend Integration — A to Z Guide

This document explains how the **AI Sell Master BD** Flutter app talks to
the BDApps (Robi / Airtel carrier billing) backend, what every file does,
and how to change the app/credentials in the future.

---

## 🏛️ Architecture Overview

```
┌──────────────────┐         ┌────────────────────────┐         ┌─────────────────────┐
│  Flutter App     │  HTTPS  │  Your PHP Backend      │  HTTPS  │  BDApps Carrier API │
│  (Android APK)   │ ───────▶│  bdappsdigitalapps.com │ ───────▶│  developer.bdapps   │
│                  │  POST   │  /NADB26113/*.php      │  POST   │  .com/...           │
└──────────────────┘         └────────────────────────┘         └─────────────────────┘
        ▲                                                                   │
        │                                                                   │
        │  ◀── SMS/USSD notification to user ───────────────────────────────┘
        │     (carrier sends OTP / dial USSD)
```

**Why the PHP proxy?**
1. The app **password** (`e94fe05549843927b1ea126fb64c1996`) is a secret.
   Hiding it server-side stops anyone from reverse-engineering the APK
   and using your BDApps quota.
2. PHP can do extra validation, logging, error handling.

---

## 🔑 Credentials (hard-coded in one place)

| What | Value |
|---|---|
| **App ID** | `APP_139335` |
| **App Password (API Key)** | `e94fe05549843927b1ea126fb64c1996` |
| **Backend Base URL** | `https://www.bdappsdigitalapps.com/NADB26113` |

Defined in **`lib/core/config/bdapps_config.dart`** (single source of truth
on the Flutter side) and mirrored in each PHP file in `backend/`.

---

## 📁 Backend Files (in `backend/`)

| File | BDApps API it calls | Purpose |
|---|---|---|
| `check_subscription.php` | `subscription/getStatus` | Check if user is REGISTERED. |
| `send_otp.php` | `subscription/otp/request` | Request OTP for first-time sub. |
| `verify_otp.php` | `subscription/otp/verify` | Verify OTP and confirm subscription. |
| `unsubscribe.php` | `subscription/send` (action=0) | Cancel subscription. |
| `sdk_file.php` | — | Reusable PHP classes (Core, SMS, USSD, Subscription). |
| `subscription_listener.php` | inbound callback | Logs carrier "subscription status changed" notifications. |
| `send_otp.php`, `verify_otp.php`, `check_subscription.php` | `log/*.txt` | Every request/response is appended for debugging. |

All PHP files share these two constants — **change them in all files** if
you migrate to a new BDApps app:

```php
$appId     = 'APP_139335';
$password  = 'e94fe05549843927b1ea126fb64c1996';
```

---

## 📁 Flutter Files (in `lib/`)

| File | Role |
|---|---|
| `core/config/bdapps_config.dart` | **Single source** for App ID, Password, Base URL. |
| `data/services/bdapps_service.dart` | Dio-based HTTP client wrapping the PHP backend. |
| `data/services/session_service.dart` | Persists active subscription to `SharedPreferences`. |
| `logic/blocs/auth_bloc.dart` | State machine: CheckSubscription → SendOTP → VerifyOTP → Authenticated. |
| `presentation/screens/auth/login_screen.dart` | UI: phone number input → `CheckSubscription`. |
| `presentation/screens/auth/otp_screen.dart` | UI: 6-digit OTP input + auto-verify. |
| `presentation/screens/subscription/subscription_screen.dart` | UI: fallback Subscribe flow (used by Dashboard's "Subscribe Now"). |
| `presentation/screens/dashboard/dashboard_screen.dart` | UI: shows ACTIVE/INACTIVE badge + one-click Unsubscribe. |

---

## 🔄 End-to-End Login Flow (step by step)

```
USER ACTION                         FLUTHER                          PHP BACKEND                          BDAPPS
─────────────────────────────────   ────────────────────────────    ──────────────────────────           ───────────────────
1. Opens app
2. RestoreSession event             AuthBloc._onRestoreSession
                                      └─ if saved session: skip to Dashboard
3. Types 01XXXXXXXXX, taps Continue  context.read<AuthBloc>().add(CheckSubscription)
4.                                   AuthBloc._onCheckSubscription
                                      └─ POST /check_subscription.php           ──────────────▶  subscription/getStatus
5.                                   Receive isActive / !isActive
6. (if not subscribed)               AuthBloc emits SubscriptionRequired
                                      listener: context.read<AuthBloc>().add(SendOTP)
7.                                   AuthBloc._onSendOTP
                                      └─ POST /send_otp.php                     ──────────────▶  subscription/otp/request
                                                                                ◀──────────────  { referenceNo: "..." }
8. Navigate to OTPScreen
9. User types 6-digit OTP           AuthBloc.add(VerifyOTP)
10.                                  AuthBloc._onVerifyOTP
                                      └─ POST /verify_otp.php                   ──────────────▶  subscription/otp/verify
                                                                                ◀──────────────  { statusCode: S1000, subscriptionStatus: REGISTERED }
                                      └─ POST /check_subscription.php           ──────────────▶  subscription/getStatus
                                                                                ◀──────────────  { subscriptionStatus: REGISTERED }
                                      └─ SessionService.saveSession
                                      └─ emit Authenticated
11. AuthWrapper detects Authenticated → MainNavigation → Dashboard
12. Dashboard shows "ACTIVE ✓" badge + Unsubscribe button
```

### 🔁 Logout / Unsubscribe flow

```
USER ACTION                         FLUTHER                          PHP BACKEND                          BDAPPS
─────────────────────────────────   ────────────────────────────    ──────────────────────────           ───────────────────
1. Tap "Unsubscribe"                 _confirmUnsubscribe() dialog
2. Tap "Yes, Unsubscribe"            AuthBloc.add(Unsubscribe(phone))
3.                                   AuthBloc._onUnsubscribe
                                      └─ POST /unsubscribe.php                 ──────────────▶  subscription/send (action=0)
                                                                                ◀──────────────  { subscriptionStatus: UNREGISTERED }
                                      └─ SessionService.clearSession()
                                      └─ emit Unauthenticated
4. AuthWrapper → LoginScreen
```

---

## 🛠️ Setup / Configuration Steps

### 1. **App ID + Password** are already in the right places

Check:
- `lib/core/config/bdapps_config.dart` (Flutter)
- `backend/check_subscription.php` line 30-32
- `backend/send_otp.php` line 32-34
- `backend/verify_otp.php` line 30-32
- `backend/unsubscribe.php` line 61-62

All four PHP files use the same `APP_139335` / `e94fe05549843927b1ea126fb64c1996` — **don't change one without changing the others**.

### 2. **Backend URL** is set in `bdapps_config.dart`

```dart
static const String backendBaseUrl =
    'https://www.bdappsdigitalapps.com/NADB26113';
```

The PHP files must be uploaded to that exact path. (Per the BDApps
contract, your account gets a unique directory like `NADB26113`.)

### 3. **Internet permission** is already in `AndroidManifest.xml` ✅

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### 4. **Verify the build**

```bash
cd "C:\Users\DEll\AndroidStudioProjects\Sell_Master_BD"
flutter clean
flutter pub get
flutter analyze
flutter build apk --release
```

APK output: `build\app\outputs\flutter-apk\app-release.apk`

---

## 🧪 Manual Test Plan

### Test 1: Existing active user (Robi / Airtel)
1. Install APK.
2. Open app → see Dashboard immediately (if `session_active` was saved).
3. If not, type a **Robi / Airtel** 01XXXXXXXXX number already subscribed.
4. Tap **Continue** → should go straight to Dashboard with green "ACTIVE ✓" badge.

### Test 2: New subscription
1. Uninstall + reinstall app.
2. Type a **Robi / Airtel** number that has never subscribed.
3. Tap **Continue** → should navigate to OTP screen.
4. Wait ~10 s for SMS OTP from BDApps.
5. Type 6-digit OTP → auto-verify → Dashboard.

### Test 3: One-click Unsubscribe
1. On Dashboard, find the **Subscription Status** card (just below AI Business Score).
2. Tap the red **Unsubscribe** button.
3. Confirmation dialog → tap **Yes, Unsubscribe**.
4. Should go back to Login screen.
5. Re-typing the same number should re-trigger the OTP flow.

### Test 4: Backend connectivity (browser)
Open this URL in a browser to verify backend is reachable:
```
https://www.bdappsdigitalapps.com/NADB26113/check_subscription.php
```
You should see JSON like `{"error":"Mobile number required"}` (since no
mobile is sent via GET).

### Test 5: Direct PHP call (Postman / curl)
```bash
curl -X POST "https://www.bdappsdigitalapps.com/NADB26113/check_subscription.php" \
     -d "user_mobile=01812345678"
```
Expected response:
```json
{
  "subscriptionStatus": "REGISTERED" | "UNREGISTERED",
  "isSubscribed": true | false,
  "statusCode": "S1000",
  "statusDetail": "Success",
  "subscriberId": "tel:8801812345678"
}
```

---

## 🔄 Migrating to a NEW BDApps app (future)

When Robi / Airtel issues you a new `applicationId` and `password`:

1. **Flutter** — edit `lib/core/config/bdapps_config.dart`:
   ```dart
   static const String applicationId = 'NEW_APP_ID';
   static const String applicationPassword = 'new_password_here';
   static const String backendBaseUrl =
       'https://www.bdappsdigitalapps.com/NEW_DIR';
   ```
2. **Backend** — for each PHP file in `backend/`, change:
   ```php
   $appId    = 'NEW_APP_ID';
   $password = 'new_password_here';
   ```
3. **Upload PHP files** to `https://www.bdappsdigitalapps.com/NEW_DIR/`.
4. **Rebuild APK**:
   ```bash
   flutter build apk --release
   ```
5. **Reinstall** on device.

---

## ⚠️ Common Gotchas

| Issue | Fix |
|---|---|
| **"There was a problem parsing the package"** when installing APK | Uninstall old version first (signature mismatch), transfer via USB (not WhatsApp), enable "Install unknown apps". |
| **OTP not received** | (a) Number must be Robi/Airtel, (b) carrier might rate-limit — wait 60s, (c) check `backend/otp_response.txt` log. |
| **`invalid response` from server** | Check `backend/otp_request.txt` for the exact payload sent. |
| **App stuck on splash screen** | Backend URL is wrong or `backend/*.php` files are not uploaded. Test with the curl command above. |
| **"Network timeout" in app** | No internet on device, or backend is down. |

---

## 📞 Quick Reference

- **Backend URL:** `https://www.bdappsdigitalapps.com/NADB26113`
- **App ID:** `APP_139335`
- **App Password:** `e94fe05549843927b1ea126fb64c1996`
- **Logs on server:** `backend/otp_request.txt`, `otp_response.txt`, `user_number.txt`, `OTP+RefNo.txt`
- **Status codes:** `S1000` = success, `E13xx` = error
- **Subscription statuses:** `REGISTERED`, `UNREGISTERED`, `INITIAL CHARGING PENDING`
- **Daily charge:** 2.78 BDT (incl. VAT + SD + SC) for Robi/Airtel users
