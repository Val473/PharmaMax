<?php
header("Content-Type: application/json");
require_once("../db.php");

try {

    $pharmacie_id = filter_input(INPUT_GET, "pharmacie_id", FILTER_VALIDATE_INT);

    if (!$pharmacie_id) {
        echo json_encode([
            "success" => false,
            "message" => "pharmacie_id manquant"
        ]);
        exit;
    }

    // 🔵 Garde active
    $stmt = $pdo->prepare("
        SELECT *
        FROM garde
        WHERE pharmacie_id = ?
        ORDER BY id DESC
        LIMIT 1
    ");
    $stmt->execute([$pharmacie_id]);
    $garde = $stmt->fetch(PDO::FETCH_ASSOC);

    $garde_id = $garde["id"] ?? null;

    // 🔵 Planning lié à garde_id
    $planning = [];

    if ($garde_id) {
        $stmt2 = $pdo->prepare("
            SELECT id, jour, heure_ouverture, heure_fermeture
            FROM pharmacie_garde
            WHERE garde_id = ?
            ORDER BY FIELD(jour,
                'Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'
            )
        ");
        $stmt2->execute([$garde_id]);
        $planning = $stmt2->fetchAll(PDO::FETCH_ASSOC);
    }

    echo json_encode([
        "success" => true,
        "data" => [
            "garde" => $garde,
            "planning" => $planning
        ]
    ]);

} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}