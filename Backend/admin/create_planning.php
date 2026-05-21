<?php
header("Content-Type: application/json");
require_once("../db.php");

try {

    $garde_id = $_POST["garde_id"];
    $jour = $_POST["jour"];
    $open = $_POST["heure_ouverture"];
    $close = $_POST["heure_fermeture"];

    $stmt = $pdo->prepare("
        INSERT INTO pharmacie_garde
        (garde_id, jour, heure_ouverture, heure_fermeture)
        VALUES (?, ?, ?, ?)
    ");

    $stmt->execute([$garde_id, $jour, $open, $close]);

    echo json_encode([
        "success" => true,
        "message" => "Planning ajouté"
    ]);

} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}