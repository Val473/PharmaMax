<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    $adminId = $_GET["admin_id"];

    /// =========================
    /// ADMIN
    /// =========================

    $adminStmt = $pdo->prepare("
        SELECT
            id,
            nom,
            prenom,
            email,
            telephone
        FROM users
        WHERE id = ?
    ");

    $adminStmt->execute([$adminId]);

    $admin = $adminStmt->fetch(PDO::FETCH_ASSOC);

    /// =========================
    /// SETTINGS
    /// =========================

    $settingsStmt = $pdo->prepare("
        SELECT *
        FROM settings
        WHERE admin_id = ?
    ");

    $settingsStmt->execute([$adminId]);

    $settings = $settingsStmt->fetch(PDO::FETCH_ASSOC);

    if (!$admin) {

    echo json_encode([

        "success" => false,
        "message" => "Admin introuvable"
    ]);

    exit;
}

    /// =========================
    /// SI PAS DE SETTINGS
    /// =========================

    if (!$settings) {

        $insert = $pdo->prepare("
            INSERT INTO settings (
                admin_id
            ) VALUES (?)
        ");

        $insert->execute([$adminId]);

        $settingsStmt->execute([$adminId]);

        $settings =
            $settingsStmt->fetch(PDO::FETCH_ASSOC);
    }

    echo json_encode([

        "success" => true,

        "admin" => $admin,

        "settings" => $settings
    ]);

} catch(Exception $e) {

    echo json_encode([

        "success" => false,

        "message" => $e->getMessage()
    ]);
}