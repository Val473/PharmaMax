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

    // =========================
    // UPDATE STATUS
    // =========================

    $update = $pdo->prepare("

        UPDATE commande

        SET status = 'Confirmée'

        WHERE id = ?

    ");

    $update->execute([
        $commande_id
    ]);

    // =========================
    // DETAILS
    // =========================

    $details = $pdo->prepare("

        SELECT
            produit_id,
            quantity

        FROM commande_detaillee

        WHERE commande_id = ?

    ");

    $details->execute([
        $commande_id
    ]);

    $items =
        $details->fetchAll(PDO::FETCH_ASSOC);

    // =========================
    // STOCK
    // =========================

    foreach ($items as $item) {

        // RETRAIT STOCK

        $stock = $pdo->prepare("

            UPDATE stock_pharmacie

            SET quantity =
                quantity - ?

            WHERE produit_id = ?

        ");

        $stock->execute([

            $item["quantity"],
            $item["produit_id"]
        ]);

        // HISTORIQUE

        $history = $pdo->prepare("

            INSERT INTO stock_mouvements
            (
                produit_id,
                type,
                quantity,
                motif
            )

            VALUES
            (?, 'sortie', ?, ?)

        ");

        $history->execute([

            $item["produit_id"],

            $item["quantity"],

            "Commande #".$commande_id
        ]);
    }

    echo json_encode([

        "success" => true,

        "message" =>
            "Commande confirmée"
    ]);

} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" =>
            $e->getMessage()
    ]);
}