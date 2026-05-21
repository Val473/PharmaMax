<?php
require "../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$admin_id = $data["admin_id"] ?? "";

if (!$admin_id) {
    echo json_encode([
        "success" => false,
        "message" => "ID requis"
    ]);
    exit;
}

$get = $pdo->prepare(
    "SELECT email FROM admins WHERE id=?"
);

$get->execute([$admin_id]);

$user = $get->fetch(PDO::FETCH_ASSOC);

if (!$user) {
    echo json_encode([
        "success" => false,
        "message" => "Admin introuvable"
    ]);
    exit;
}

$code = rand(100000, 999999);

$otp = $pdo->prepare(
    "INSERT INTO otp_verifications
    (admin_id,code,expires_at,is_used,created_at)
    VALUES(?,?,DATE_ADD(NOW(), INTERVAL 10 MINUTE),0,NOW())"
);

$otp->execute([
    $admin_id,
    $code
]);

mail(
    $user["email"],
    "Nouveau code OTP PharmaMax",
    "Votre nouveau code est : $code"
);

echo json_encode([
    "success" => true,
    "message" => "Nouveau code envoyé"
]);
?>