<?php
header("Content-Type: application/json");
require_once "../db.php";

try {

    $stmt = $conn->prepare("
        SELECT id, nom, ville, telephone, latitude, longitude
        FROM pharmacies
        WHERE is_garde = 1
        ORDER BY nom ASC
    ");

    $stmt->execute();

    echo json_encode([
        "status" => "success",
        "pharmacie_garde" => $stmt->fetchAll(PDO::FETCH_ASSOC)
    ]);

} catch (Exception $e) {
    echo json_encode([
        "status" => "error",
        "message" => $e->getMessage()
    ]);
}