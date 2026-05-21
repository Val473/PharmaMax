<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    $admin_id = intval($_GET["admin_id"] ?? 0);

    // =========================
    // PHARMACIE
    // =========================

    $pharmacy = $pdo->prepare("
        SELECT id
        FROM pharmacies
        WHERE admin_id = ?
        LIMIT 1
    ");

    $pharmacy->execute([$admin_id]);

    $pharmacie = $pharmacy->fetch(PDO::FETCH_ASSOC);

    if (!$pharmacie) {

        echo json_encode([
            "success" => false
        ]);

        exit;
    }

    $pharmacie_id = $pharmacie["id"];

    // =========================
    // STOCK
    // =========================

    $stmt = $pdo->prepare("

        SELECT

            p.id,
            p.nom,

            IFNULL(s.quantity, 0)
            AS stock

        FROM un_produit p

        LEFT JOIN stock_pharmacie s
            ON s.produit_id = p.id

        WHERE p.pharmacie_id = ?

        ORDER BY p.nom ASC

    ");

    $stmt->execute([$pharmacie_id]);

    $stocks = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "stocks" => $stocks
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}