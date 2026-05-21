<?php
header("Content-Type: application/json");
require_once("../db.php");

try {

    $pharmacie_id = filter_input(INPUT_POST, "pharmacie_id", FILTER_VALIDATE_INT);
    $is_active = $_POST["is_active"] ?? null;

    if (!$pharmacie_id || $is_active === null) {
        echo json_encode([
            "success" => false,
            "message" => "Données manquantes"
        ]);
        exit;
    }

    $is_active = filter_var($is_active, FILTER_VALIDATE_BOOLEAN) ? 1 : 0;

    $stmt = $pdo->prepare("
        INSERT INTO garde (pharmacie_id, is_active, created_at, updated_at)
        VALUES (?, ?, NOW(), NOW())
        ON DUPLICATE KEY UPDATE
            is_active = VALUES(is_active),
            updated_at = NOW()
    ");

    $stmt->execute([$pharmacie_id, $is_active]);

    echo json_encode([
        "success" => true,
        "data" => [
            "pharmacie_id" => $pharmacie_id,
            "is_active" => $is_active
        ]
    ]);

} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}