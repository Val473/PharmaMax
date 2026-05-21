<?php
require "../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$nom = trim($data["nom"] ?? "");
$email = trim($data["email"] ?? "");
$password = trim($data["password"] ?? "");

if (!$nom || !$email || !$password) {
    echo json_encode([
        "success" => false,
        "message" => "Champs requis"
    ]);
    exit;
}

$check = $pdo->prepare(
    "SELECT id FROM admins WHERE email=?"
);
$check->execute([$email]);

if ($check->rowCount() > 0) {
    echo json_encode([
        "success" => false,
        "message" => "Email déjà utilisé"
    ]);
    exit;
}

$hash = password_hash(
    $password,
    PASSWORD_DEFAULT
);

$sql = $pdo->prepare(
    "INSERT INTO admins(nom,email,password,created_at)
     VALUES(?,?,?,NOW())"
);

$sql->execute([
    $nom,
    $email,
    $hash
]);

echo json_encode([
    "success" => true,
    "message" => "Compte créé avec succès"
]);
?>