<?php

header("Content-Type: application/json");
require_once("../db.php");

try {

    $admin_id = $_GET["admin_id"];

    $stmt = $pdo->prepare("
        SELECT 
            p.id,
            p.nom,
            sp.quantity,
            p.stock_minimum
        FROM un_produit p
        INNER JOIN stock_pharmacie sp ON sp.produit_id = p.id
        WHERE p.pharmacie_id IN (
            SELECT id FROM pharmacies WHERE admin_id = ?
        )
        AND sp.quantity <= p.stock_minimum
    ");

    $stmt->execute([$admin_id]);
    $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "alerts" => $data
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}