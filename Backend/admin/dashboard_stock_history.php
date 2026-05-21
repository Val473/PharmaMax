<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    $produit_id =
        intval($_GET["produit_id"] ?? 0);

    $stmt = $pdo->prepare("

        SELECT

            type,
            quantity,
            motif,
            created_at

        FROM stock_mouvements

        WHERE produit_id = ?

        ORDER BY id DESC

    ");

    $stmt->execute([$produit_id]);

    $historique =
        $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([

        "success" => true,

        "historique" => $historique
    ]);

} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" => $e->getMessage()
    ]);
}