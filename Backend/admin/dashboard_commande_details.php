<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    $commande_id =
        intval($_GET["commande_id"] ?? 0);

    $stmt = $pdo->prepare("

        SELECT

            d.quantity,
            d.prix,

            p.nom

        FROM commande_detaillee d

        INNER JOIN un_produit p
            ON p.id = d.produit_id

        WHERE d.commande_id = ?

    ");

    $stmt->execute([
        $commande_id
    ]);

    $details =
        $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([

        "success" => true,

        "details" => $details
    ]);

} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" =>
            $e->getMessage()
    ]);
}