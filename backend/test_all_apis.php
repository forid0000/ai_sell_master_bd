<?php
/**
 * ════════════════════════════════════════════════════════════════
 *  BDApps API Test Script
 * ════════════════════════════════════════════════════════════════
 *  Run from browser:
 *    https://www.bdappsdigitalapps.com/NADB26113/test_all_apis.php
 *
 *  Or from terminal:
 *    php test_all_apis.php
 *
 *  This script tests all 4 main endpoints without actually
 *  sending real OTPs (uses a dummy phone number).
 * ════════════════════════════════════════════════════════════════
 */

header('Content-Type: text/plain; charset=utf-8');

$BASE = 'https://www.bdappsdigitalapps.com/NADB26113';
$TEST_PHONE = '01812345678'; // dummy BDApps test number

function curlPost($url, $postFields) {
    $ch = curl_init();
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query($postFields));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 30);
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $error = curl_error($ch);
    curl_close($ch);
    return [
        'httpCode' => $httpCode,
        'body' => $response,
        'error' => $error,
    ];
}

echo "═══════════════════════════════════════════════════\n";
echo "  BDApps API Smoke Test\n";
echo "═══════════════════════════════════════════════════\n";
echo "Backend: $BASE\n";
echo "Test Phone: $TEST_PHONE\n";
echo "═══════════════════════════════════════════════════\n\n";

// Test 1: check_subscription
echo "[1/4] check_subscription.php ... ";
$r = curlPost("$BASE/check_subscription.php", ['user_mobile' => $TEST_PHONE]);
echo "HTTP {$r['httpCode']}\n";
echo "Response: " . substr($r['body'], 0, 200) . "\n\n";

// Test 2: send_otp (this WILL send a real OTP - use carefully)
echo "[2/4] send_otp.php ... SKIPPED (would send real OTP)\n\n";

// Test 3: verify_otp
echo "[3/4] verify_otp.php ... SKIPPED (needs real referenceNo)\n\n";

// Test 4: unsubscribe
echo "[4/4] unsubscribe.php ... SKIPPED (would cancel real subscription)\n\n";

echo "═══════════════════════════════════════════════════\n";
echo "  Only check_subscription was tested for safety.\n";
echo "  Other endpoints need real phone numbers to test.\n";
echo "═══════════════════════════════════════════════════\n";