<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    $stmt = $pdo->prepare("
        UPDATE notifications
        SET is_read = 1
    ");

    $stmt->execute();

    echo json_encode([

        "success" => true,
        "message" => "Toutes les notifications sont lues"
    ]);

} catch(Exception $e) {

    echo json_encode([

        "success" => false,
        "message" => $e->getMessage()
    ]);
}