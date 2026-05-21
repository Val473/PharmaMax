<?php

header("Content-Type: application/json");
require_once("../db.php");

try {

    $stmt = $pdo->prepare("
        SELECT 
            id,
            nom,
            prenom,
            email,
            telephone,
            date_created
        FROM users
        WHERE role = 'client'
        ORDER BY date_created DESC
    ");

    $stmt->execute();

    $clients = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "clients" => $clients
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}