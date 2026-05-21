<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: *");
header("Content-Type: application/json");


require_once("../db.php");

try {

    $admin_id = $_GET["admin_id"];

    $stmt = $pdo->prepare("
        SELECT *
        FROM pharmacies
        WHERE admin_id = ?
        LIMIT 1
    ");

    $stmt->execute([$admin_id]);

    $pharmacy = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($pharmacy) {

        echo json_encode([
            "success" => true,
            "has_pharmacy" => true,
            "pharmacy" => $pharmacy
        ]);

    } else {

        echo json_encode([
            "success" => true,
            "has_pharmacy" => false
        ]);
    }

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}