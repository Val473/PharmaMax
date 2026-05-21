<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    // =========================
    // ADMIN ID
    // =========================

    $admin_id = intval($_GET["admin_id"] ?? 0);

    if (!$admin_id) {

        echo json_encode([
            "success" => false,
            "message" => "admin_id manquant"
        ]);

        exit;
    }

    // =========================
    // PHARMACIE ADMIN
    // =========================

    $pharmacy = $pdo->prepare("
        SELECT id
        FROM pharmacies
        WHERE admin_id = ?
        LIMIT 1
    ");

    $pharmacy->execute([$admin_id]);

    $pharmacie = $pharmacy->fetch(PDO::FETCH_ASSOC);

    if (!$pharmacie) {

        echo json_encode([
            "success" => false,
            "message" => "Pharmacie introuvable"
        ]);

        exit;
    }

    $pharmacie_id = $pharmacie["id"];

    // =========================
    // PRODUITS
    // =========================

    $stmt = $pdo->prepare("

        SELECT

            p.id,
            p.nom,
            p.description,
            p.prix,
            p.expiration_date,
            p.disponible,
            p.created_at,

            c.nom AS categorie,

            IFNULL(s.quantity, 0) AS stock

        FROM un_produit p

        LEFT JOIN categories c
            ON c.id = p.categorie_id

        LEFT JOIN stock_pharmacie s
            ON s.produit_id = p.id

        WHERE p.pharmacie_id = ?

        ORDER BY p.id DESC

    ");

    $stmt->execute([$pharmacie_id]);

    $produits = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "produits" => $produits
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}