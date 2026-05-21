<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    $admin_id =
        intval($_GET["admin_id"] ?? 0);

    // =========================
    // PHARMACIE
    // =========================

    $pharmacy = $pdo->prepare("

        SELECT id
        FROM pharmacies
        WHERE admin_id = ?

    ");

    $pharmacy->execute([$admin_id]);

    $pharmacie =
        $pharmacy->fetch(PDO::FETCH_ASSOC);

    if (!$pharmacie) {

        echo json_encode([
            "success" => false
        ]);

        exit;
    }

    // =========================
    // COMMANDES
    // =========================

    $stmt = $pdo->prepare("

        SELECT

            c.id,
            c.status,
            c.total,
            c.date_commande,

            u.nom,
            u.prenom

        FROM commande c

        INNER JOIN users u
            ON u.id = c.user_id

        WHERE c.pharmacie_id = ?

        ORDER BY c.id DESC

    ");

    $stmt->execute([
        $pharmacie["id"]
    ]);

    $commandes =
        $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([

        "success" => true,

        "commandes" =>
            $commandes
    ]);

} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" =>
            $e->getMessage()
    ]);
}