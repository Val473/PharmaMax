<?php
// my_pharmacy.php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

require_once("../db.php");

try {

    $admin_id = $_GET["admin_id"] ?? null;

    if (!$admin_id) {

        echo json_encode([
            "success" => false,
            "has_pharmacy" => false
        ]);

        exit;
    }

    $stmt = $pdo->prepare("
        SELECT *
        FROM pharmacies
        WHERE admin_id = ?
        LIMIT 1
    ");

    $stmt->execute([$admin_id]);

    $pharmacy = $stmt->fetch(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "has_pharmacy" => $pharmacy ? true : false,
        "data" => $pharmacy
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}