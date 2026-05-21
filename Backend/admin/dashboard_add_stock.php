<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

$data = json_decode(
    file_get_contents("php://input"),
    true
);

try {

    $produit_id = intval($data["produit_id"]);
    $quantity = intval($data["quantity"]);

    // =========================
    // UPDATE STOCK
    // =========================

    $stmt = $pdo->prepare("

        UPDATE stock_pharmacie

        SET quantity = quantity + ?

        WHERE produit_id = ?

    ");

    $stmt->execute([
        $quantity,
        $produit_id
    ]);

    // =========================
    // HISTORIQUE
    // =========================

    $history = $pdo->prepare("

        INSERT INTO stock_mouvements
        (
            produit_id,
            type,
            quantity,
            motif
        )

        VALUES (?, 'entree', ?, ?)

    ");

    $history->execute([
        $produit_id,
        $quantity,
        "Ajout stock admin"
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Stock ajouté"
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}