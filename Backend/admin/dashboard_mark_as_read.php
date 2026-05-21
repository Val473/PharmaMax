<?php

header("Content-Type: application/json");
require_once("../db.php");

try {

    $id = $_POST["id"];

    $stmt = $pdo->prepare("
        UPDATE notifications
        SET is_read = 1
        WHERE id = ?
    ");

    $stmt->execute([$id]);

    echo json_encode([
        "success" => true,
        "message" => "Notification marquée comme lue"
    ]);

} catch(Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}