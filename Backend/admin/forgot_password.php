<?php
require "../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$email = trim($data["email"] ?? "");

if (!$email) {
    echo json_encode([
        "success" => false,
        "message" => "Email requis"
    ]);
    exit;
}

$sql = $pdo->prepare(
    "SELECT * FROM admins WHERE email=?"
);

$sql->execute([$email]);

$user = $sql->fetch(PDO::FETCH_ASSOC);

if (!$user) {
    echo json_encode([
        "success" => false,
        "message" => "Compte introuvable"
    ]);
    exit;
}

mail(
    $email,
    "Réinitialisation mot de passe",
    "Contactez l'administrateur système pour réinitialiser votre mot de passe."
);

echo json_encode([
    "success" => true,
    "message" => "Email envoyé"
]);
?>