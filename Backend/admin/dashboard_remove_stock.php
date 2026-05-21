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
    // STOCK ACTUEL
    // =========================

    $check = $pdo->prepare("
        SELECT quantity
        FROM stock_pharmacie
        WHERE produit_id = ?
    ");

    $check->execute([$produit_id]);

    $stock = $check->fetch(PDO::FETCH_ASSOC);

    if (!$stock || $stock["quantity"] < $quantity) {

        echo json_encode([
            "success" => false,
            "message" => "Stock insuffisant"
        ]);

        exit;
    }

    // =========================
    // RETRAIT
    // =========================

    $stmt = $pdo->prepare("

        UPDATE stock_pharmacie

        SET quantity = quantity - ?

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

        VALUES (?, 'sortie', ?, ?)

    ");

    $history->execute([
        $produit_id,
        $quantity,
        "Retrait stock admin"
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Stock retiré"
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}