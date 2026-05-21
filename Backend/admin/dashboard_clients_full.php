<?php

header("Content-Type: application/json");
require_once("../db.php");

try {

    /// =========================
    /// CLIENTS
    /// =========================

    $clientsStmt = $pdo->prepare("

        SELECT
            id,
            nom,
            prenom,
            email,
            telephone,
            date_created

        FROM users

        WHERE role = 'client'

        ORDER BY id DESC

    ");

    $clientsStmt->execute();

    $clients = $clientsStmt->fetchAll(PDO::FETCH_ASSOC);

    /// =========================
    /// TOTAL CLIENTS
    /// =========================

    $totalClientsStmt = $pdo->query("

        SELECT COUNT(*) as total
        FROM users
        WHERE role = 'client'

    ");

    $totalClients =
        $totalClientsStmt->fetchColumn();

    /// =========================
    /// NOUVEAUX CLIENTS (7 JOURS)
    /// =========================

    $newClientsStmt = $pdo->query("

        SELECT COUNT(*) as total

        FROM users

        WHERE role = 'client'

        AND date_created >=
        DATE_SUB(NOW(), INTERVAL 7 DAY)

    ");

    $newClients =
        $newClientsStmt->fetchColumn();

    /// =========================
    /// RESPONSE
    /// =========================

    echo json_encode([

        "success" => true,

        "clients" => $clients,

        "stats" => [

            "total" =>
                intval($totalClients),

            "new" =>
                intval($newClients)
        ]
    ]);

} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" => $e->getMessage()
    ]);
}