<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    /// =========================
    /// NOTIFICATIONS
    /// =========================

    $stmt = $pdo->prepare("
        SELECT *
        FROM notifications
        ORDER BY created_at DESC
    ");

    $stmt->execute();

    $notifications =
        $stmt->fetchAll(PDO::FETCH_ASSOC);

    /// =========================
    /// TOTAL
    /// =========================

    $total = $pdo->query("
        SELECT COUNT(*)
        FROM notifications
    ")->fetchColumn();

    /// =========================
    /// NON LUES
    /// =========================

    $unread = $pdo->query("
        SELECT COUNT(*)
        FROM notifications
        WHERE is_read = 0
    ")->fetchColumn();

    /// =========================
    /// ALERTES
    /// =========================

    $alerts = $pdo->query("
        SELECT COUNT(*)
        FROM notifications
        WHERE type = 'warning'
    ")->fetchColumn();

    echo json_encode([

        "success" => true,

        "stats" => [

            "total" => intval($total),

            "unread" => intval($unread),

            "alerts" => intval($alerts)
        ],

        "notifications" => $notifications
    ]);

} catch(Exception $e) {

    echo json_encode([

        "success" => false,

        "message" => $e->getMessage()
    ]);
}