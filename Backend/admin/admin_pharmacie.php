// gardes/toggle_garde.php

<?php
require_once "../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$pharmacie_id = $data['pharmacie_id'] ?? null;
$is_garde = $data['is_garde'] ?? 0;

$stmt = $pdo->prepare("
UPDATE pharmacies SET is_garde = ? WHERE id = ?
");

$stmt->execute([$is_garde, $pharmacie_id]);

echo json_encode([
    "status" => "success",
    "message" => "Statut garde mis à jour"
]);