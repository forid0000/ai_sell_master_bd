<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

/**
 * Read the raw request body once and decode it as JSON. PHP's $_POST is only
 * populated for application/x-www-form-urlencoded requests, so we can't rely
 * on it when the Flutter Dio client sends Content-Type: application/json.
 *
 * @return array<string, mixed>
 */
function readJsonBody(): array {
    $raw = file_get_contents('php://input');
    if ($raw === false || $raw === '') {
        return [];
    }
    $decoded = json_decode($raw, true);
    return is_array($decoded) ? $decoded : [];
}

$rawMobile = readJsonBody()['user_mobile'] ?? '';
if (!is_string($rawMobile)) {
    $rawMobile = '';
}
$digits = preg_replace('/\D+/', '', $rawMobile);

// Accept 018xxxxxxxx, 88018xxxxxxxx, or 8818xxxxxxxx and normalize to 018xxxxxxxx
if (strpos($digits, '880') === 0 && strlen($digits) === 13) {
    $digits = '0' . substr($digits, 3);
} elseif (strpos($digits, '88') === 0 && strlen($digits) === 12) {
    $digits = '0' . substr($digits, 2);
} elseif (strlen($digits) === 10 && preg_match('/^(13|14|15|16|17|18|19)/', $digits)) {
    $digits = '0' . $digits;
}

// Validate Bangladesh mobile number (013-019)
if (!preg_match('/^01[3-9][0-9]{8}$/', $digits)) {
    echo json_encode([
        'error' => 'Invalid mobile number format',
        'providedNumber' => $rawMobile
    ]);
    exit;
}

// bdapps subscriberId format
$subscriberId = 'tel:88' . $digits;

$requestData = [
    'version' => '1.0',
    'applicationId' => 'APP_139335',
    'password' => 'e94fe05549843927b1ea126fb64c1996',
    'subscriberId' => $subscriberId,
];

$requestJson = json_encode($requestData);

// BDApps subscription status API
$url = 'https://developer.bdapps.com/subscription/getStatus';
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $url);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, $requestJson);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_TIMEOUT, 10);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'Content-Length: ' . strlen($requestJson),
]);

$responseJson = curl_exec($ch);
$curlError = curl_error($ch);
curl_close($ch);

if ($responseJson === false) {
    echo json_encode([
        'error' => 'cURL failed',
        'details' => $curlError,
    ]);
    exit;
}

$response = json_decode($responseJson, true);
if (!is_array($response)) {
    echo json_encode(['error' => 'Invalid response']);
    exit;
}

$status = strtoupper(trim($response['subscriptionStatus'] ?? ''));

// Per getStatus contract, subscription status is REGISTERED or UNREGISTERED.
$isSubscribed = ($status === 'REGISTERED');

echo json_encode([
    'subscriptionStatus' => $status,
    'isSubscribed' => $isSubscribed,
    'statusCode' => $response['statusCode'] ?? null,
    'statusDetail' => $response['statusDetail'] ?? null,
    'version' => $response['version'] ?? null,
    'subscriberId' => $subscriberId
]);
?>
