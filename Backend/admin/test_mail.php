<?php
require __DIR__ . '/../vendor/autoload.php';

use PHPMailer\PHPMailer\PHPMailer;

$mail = new PHPMailer(true);

try {

    $mail->isSMTP();
    $mail->Host = 'smtp.gmail.com';
    $mail->SMTPAuth = true;

    $mail->Username = 'tonemail@gmail.com';
    $mail->Password = 'APP_PASSWORD';

    $mail->SMTPSecure = 'tls';
    $mail->Port = 587;

    $mail->setFrom('tonemail@gmail.com', 'PharmaMax');
    $mail->addAddress('tonemail@gmail.com');

    $mail->Subject = 'Test SMTP';
    $mail->Body = 'Si tu reçois ça → SMTP OK 🔥';

    $mail->send();

    echo "MAIL OK";

} catch (Exception $e) {
    echo "ERROR: " . $mail->ErrorInfo;
}