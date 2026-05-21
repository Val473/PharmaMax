<?php
header("Content-Type: application/json");
require "../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$admin_id = $data["admin_id"] ?? null;

if (!$admin_id) {
    echo json_encode([
        "success" => false,
        "message" => "Admin requis"
    ]);
    exit;
}

// 🔥 générer token
$token = bin2hex(random_bytes(32));

// supprimer anciennes sessions
$pdo->prepare("DELETE FROM sessions WHERE admin_id = ?")
    ->execute([$admin_id]);

// créer nouvelle session
$stmt = $pdo->prepare("
    INSERT INTO sessions (admin_id, token)
    VALUES (?, ?)
");

$stmt->execute([$admin_id, $token]);

echo json_encode([
    "success" => true,
    "token" => $token
]);