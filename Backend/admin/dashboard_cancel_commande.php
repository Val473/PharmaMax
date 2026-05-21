<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

$data = json_decode(
    file_get_contents("php://input"),
    true
);

try {

    $commande_id =
        intval($data["commande_id"]);

    $stmt = $pdo->prepare("

        UPDATE commande

        SET status = 'Annulée'

        WHERE id = ?

    ");

    $stmt->execute([
        $commande_id
    ]);

    echo json_encode([

        "success" => true,

        "message" =>
            "Commande annulée"
    ]);

} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" =>
            $e->getMessage()
    ]);
}