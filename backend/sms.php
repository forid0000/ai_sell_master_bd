<?php

ini_set('error_log', 'sms-app-error.log');
require 'sdk_file.php';

$appid = "APP_139335";
$apppassword = "e94fe05549843927b1ea126fb64c1996";
$logger = new Logger();

try {
    
    $myfile = fopen("report.txt", "a+") or die("Unable to open file!");
    $unregFile = fopen("unreg.txt", "a+") or die("Unable to open file!");

    // Creating a receiver and initialize it with the incoming data
    $receiver = new SMSReceiver(file_get_contents('php://input'));
    $sender = new SmsSender("https://developer.bdapps.com/sms/send", $appid, $apppassword);
    
    $message = $receiver->getMessage(); // Get the message sent to the app
    $address = $receiver->getAddress(); // Get the phone no from which the message was sent 
    
    file_put_contents("Maskednumber_from_SMS.txt", $address);
    
    $a = explode(" ", $message);
    $b = "";
    for ($i = 1; $i < sizeof($a); $i++) {
        $b = $b . ' ' . $a[$i];
    }
    $message = trim($b);
    
    // ---------- Send a SMS to a particular user (Fixed $message variable) ----------
    $response = $sender->sms("MT: your msg is [".$message."(MO)]- Reaz", $address);
    
    file_put_contents("res.txt", $response);

    fwrite($myfile, date("Y-m-d", time()) . " , " . $address . " , " . $message . "\n");
    
    // Close opened files
    fclose($myfile);
    fclose($unregFile);
    
} catch(SMSServiceException $e) {
    $logger->WriteLog($e->getErrorCode() . " " . $e->getErrorMessage() . "\n");
}

?>