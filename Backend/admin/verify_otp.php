<?php

header("Content-Type: application/json");
include "../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$admin_id = $data["admin_id"] ?? "";
$code     = $data["code"] ?? "";

if ($admin_id == "" || $code == "") {
    echo json_encode([
        "success" => false,
        "message" => "Champs requis"
    ]);
    exit;
}

// CHECK OTP VALID
$sql = $pdo->prepare("
SELECT * FROM otp_verifications
WHERE admin_id=?
AND code=?
AND is_used=0
AND expires_at >= NOW()
ORDER BY id DESC LIMIT 1
");

$sql->execute([
    $admin_id,
    $code
]);

$otp = $sql->fetch(PDO::FETCH_ASSOC);

if (!$otp) {
    echo json_encode([
        "success" => false,
        "message" => "Code invalide ou expiré"
    ]);
    exit;
}

// MARK AS USED
$update = $pdo->prepare("
UPDATE otp_verifications
SET is_used=1
WHERE id=?
");

$update->execute([$otp["id"]]);

echo json_encode([
    "success" => true,
    "message" => "Connexion validée"
]);
?>