<?php

header('Content-Type: application/json');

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

$date_ = date("Y-m-d h:i:sa");

$body = readJsonBody();
$user_otp = isset($body['Otp']) ? trim((string)$body['Otp']) : '';
$referenceNo = isset($body['referenceNo']) ? trim((string)$body['referenceNo']) : '';

if (empty($user_otp) || empty($referenceNo)) {
    echo json_encode(array(
        'statusCode' => 'FAILED',
        'message' => 'Missing OTP or referenceNo',
        'statusDetail' => 'OTP and reference number are required'
    ));
    exit;
}

// Log OTP verification attempt — silently skip if the file can't be opened
// so a logging failure never replaces our JSON response with a non-JSON
// HTML error page.
try {
    $myfile = @fopen("OTP+RefNo.txt", "a+");
    if ($myfile !== false) {
        fwrite($myfile, "OTP:" . $user_otp . " RefNo:" . $referenceNo . " Date:" . $date_ . "\n");
        fclose($myfile);
    }
} catch (Exception $e) {
    // Continue even if logging fails
}

$requestData = array(
    "applicationId" => "APP_139335",
    "password" => "e94fe05549843927b1ea126fb64c1996",
    "referenceNo" => $referenceNo,
    "otp" => $user_otp
);

$requestJson = json_encode($requestData);

$url = "https://developer.bdapps.com/subscription/otp/verify";
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $url);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, $requestJson);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, array(
    "Content-Type: application/json",
    "Content-Length: " . strlen($requestJson)
));
curl_setopt($ch, CURLOPT_TIMEOUT, 15);

$responseJson = curl_exec($ch);

if ($responseJson === false) {
    $error = curl_error($ch);
    curl_close($ch);
    echo json_encode(array(
        'statusCode' => 'FAILED',
        'message' => 'Connection error: ' . $error,
        'statusDetail' => 'Unable to connect to BDApps server'
    ));
    exit;
}

curl_close($ch);

$response = json_decode($responseJson, true);

if ($response === null) {
    echo json_encode(array(
        'statusCode' => 'FAILED',
        'message' => 'Invalid API response',
        'statusDetail' => 'Failed to parse BDApps response',
        'rawResponse' => $responseJson
    ));
    exit;
}

// Return the response from BDApps
echo json_encode(array(
    'statusCode' => isset($response['statusCode']) ? $response['statusCode'] : 'FAILED',
    'statusDetail' => isset($response['statusDetail']) ? $response['statusDetail'] : '',
    'subscriptionStatus' => isset($response['subscriptionStatus']) ? $response['subscriptionStatus'] : '',
    'subscriberId' => isset($response['subscriberId']) ? $response['subscriberId'] : '',
    'version' => isset($response['version']) ? $response['version'] : ''
));

?>