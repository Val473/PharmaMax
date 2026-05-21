<?php
header("Content-Type: application/json");
require_once("../db.php");

try {

    $pharmacie_id = $_GET["pharmacie_id"];

    $stmt = $pdo->prepare("
        SELECT *
        FROM pharmacie_garde
        WHERE pharmacie_id = ?
    ");
    $stmt->execute([$pharmacie_id]);

    echo json_encode([
        "success" => true,
        "data" => $stmt->fetchAll(PDO::FETCH_ASSOC)
    ]);

} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}