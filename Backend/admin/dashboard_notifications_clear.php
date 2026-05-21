<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    $stmt = $pdo->prepare("
        DELETE FROM notifications
    ");

    $stmt->execute();

    echo json_encode([

        "success" => true,
        "message" => "Notifications supprimées"
    ]);

} catch(Exception $e) {

    echo json_encode([

        "success" => false,
        "message" => $e->getMessage()
    ]);
}