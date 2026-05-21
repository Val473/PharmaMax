<?php
header("Content-Type: application/json");
require_once("../db.php");

try {

    $id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);
    $ouvert = $_POST["heure_ouverture"] ?? null;
    $ferme = $_POST["heure_fermeture"] ?? null;

    if (!$id || !$ouvert || !$ferme) {
        echo json_encode([
            "success" => false,
            "message" => "Données invalides"
        ]);
        exit;
    }

    function isValidTime($t) {
        return preg_match("/^([01]\d|2[0-3]):([0-5]\d)$/", $t);
    }

    if (!isValidTime($ouvert) || !isValidTime($ferme)) {
        echo json_encode([
            "success" => false,
            "message" => "Format heure invalide"
        ]);
        exit;
    }

    $stmt = $pdo->prepare("
        UPDATE pharmacie_garde
        SET heure_ouverture = ?,
            heure_fermeture = ?
        WHERE id = ?
    ");

    $stmt->execute([$ouvert, $ferme, $id]);

    echo json_encode([
        "success" => true,
        "data" => [
            "id" => $id,
            "heure_ouverture" => $ouvert,
            "heure_fermeture" => $ferme
        ]
    ]);

} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}