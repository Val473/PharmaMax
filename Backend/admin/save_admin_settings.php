<?php

header("Content-Type: application/json");

require_once("../db.php");

$data = json_decode(file_get_contents("php://input"), true);

try {

    $stmt = $pdo->prepare("

        UPDATE settings SET

            notif_commande = ?,
            notif_stock = ?,
            notif_clients = ?,
            mode_sombre = ?,
            double_auth = ?

        WHERE admin_id = ?

    ");

    $stmt->execute([

        $data["notif_commande"],
        $data["notif_stock"],
        $data["notif_clients"],
        $data["mode_sombre"],
        $data["double_auth"],
        $data["admin_id"]

    ]);

    echo json_encode([

        "success" => true,
        "message" => "Paramètres sauvegardés"
    ]);

} catch(Exception $e) {

    echo json_encode([

        "success" => false,
        "message" => $e->getMessage()
    ]);
}