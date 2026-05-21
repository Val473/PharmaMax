<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    $admin_id = $_GET["admin_id"];

    $stmt = $pdo->prepare("
        SELECT *
        FROM profile
        WHERE admin_id = ?
        LIMIT 1
    ");

    $stmt->execute([$admin_id]);

    $profile = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$profile) {

        echo json_encode([
            "success" => false,
            "message" => "Profil introuvable"
        ]);

        exit;
    }

    echo json_encode([
        "success" => true,
        "profile" => $profile
    ]);

} catch(Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}