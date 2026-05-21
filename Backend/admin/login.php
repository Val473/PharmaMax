<?php

header("Content-Type: application/json; charset=UTF-8");
error_reporting(0);

require "../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$email = trim($data["email"] ?? "");
$password = trim($data["password"] ?? "");

if (!$email || !$password) {
    echo json_encode([
        "success" => false,
        "message" => "Champs requis"
    ]);
    exit;
}

$sql = $pdo->prepare("SELECT * FROM admins WHERE email=?");
$sql->execute([$email]);

$user = $sql->fetch(PDO::FETCH_ASSOC);

if (!$user) {
    echo json_encode([
        "success" => false,
        "message" => "Compte introuvable"
    ]);
    exit;
}

if (!password_verify($password, $user["password"])) {
    echo json_encode([
        "success" => false,
        "message" => "Mot de passe incorrect"
    ]);
    exit;
}

// 🔐 GENERATE OTP
$code = rand(100000, 999999);

// SAVE OTP
$otp = $pdo->prepare("
INSERT INTO otp_verifications
(admin_id, code, expires_at, is_used)
VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 10 MINUTE), 0)
");

$otp->execute([
    $user["id"],
    $code
]);

// 📧 EMAIL (PRODUCTION)
// IMPORTANT: nécessite SMTP configuré (ou PHPMailer)
require __DIR__ . '/../vendor/autoload.php';

use PHPMailer\PHPMailer\PHPMailer;

$mail = new PHPMailer(true);

$mail->isSMTP();
$mail->Host = 'smtp.gmail.com';
$mail->SMTPAuth = true;

$mail->Username = 'landrytonoukouin3@gmail.com';
$mail->Password = 'uaqu zobw hnqj hqqa';

$mail->SMTPSecure = 'tls';
$mail->Port = 587;

$mail->setFrom('landrytonoukouin3@gmail.com', 'PharmaMax');
$mail->addAddress($email);

$mail->Subject = 'Code OTP PharmaMax';
$mail->Body = "Votre code OTP est : $code";

$mail->send();

echo json_encode([
    "success" => true,
    "step" => "otp",
    "admin_id" => $user["id"],
    "message" => "Code envoyé par email"
]);
?>