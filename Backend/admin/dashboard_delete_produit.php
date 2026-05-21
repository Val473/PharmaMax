<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    $id = intval($_GET["id"] ?? 0);

    if (!$id) {

        echo json_encode([
            "success" => false,
            "message" => "ID manquant"
        ]);

        exit;
    }

    // supprimer stock lié
    $pdo->prepare("
        DELETE FROM stock_pharmacie
        WHERE produit_id = ?
    ")->execute([$id]);

    // supprimer produit
    $stmt = $pdo->prepare("
        DELETE FROM un_produit
        WHERE id = ?
    ");

    $stmt->execute([$id]);

    echo json_encode([
        "success" => true,
        "message" => "Produit supprimé"
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}