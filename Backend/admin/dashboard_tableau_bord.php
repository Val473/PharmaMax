<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    if (!isset($_GET["admin_id"])) {
        echo json_encode([
            "success" => false,
            "message" => "admin_id manquant"
        ]);
        exit();
    }

    $admin_id = intval($_GET["admin_id"]);

    // ===================================
    // PHARMACIE DE L'ADMIN
    // ===================================
    $stmt = $pdo->prepare("
        SELECT id, nom
        FROM pharmacies
        WHERE admin_id = ?
        LIMIT 1
    ");
    $stmt->execute([$admin_id]);

    $pharmacy = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$pharmacy) {
        echo json_encode([
            "success" => false,
            "message" => "Pharmacie introuvable"
        ]);
        exit();
    }

    $pharmacie_id = $pharmacy["id"];


    $stmt = $pdo->prepare("
    SELECT nom, email
    FROM admins
    WHERE id = ?
");
$stmt->execute([$admin_id]);
$admin = $stmt->fetch(PDO::FETCH_ASSOC);

    // ===================================
    // KPI
    // ===================================

    // Produits
    $stmt = $pdo->prepare("
        SELECT COUNT(*) total
        FROM un_produit
        WHERE pharmacie_id = ?
    ");
    $stmt->execute([$pharmacie_id]);
    $produits = $stmt->fetch()["total"];

    // Stock faible
    $stmt = $pdo->prepare("
        SELECT COUNT(*) total
        FROM stock_pharmacie sp
        INNER JOIN un_produit p ON p.id = sp.produit_id
        WHERE p.pharmacie_id = ?
        AND sp.quantity <= 5
    ");
    $stmt->execute([$pharmacie_id]);
    $stock_faible = $stmt->fetch()["total"];

    // Commandes
    $stmt = $pdo->prepare("
        SELECT COUNT(*) total
        FROM commande
        WHERE pharmacie_id = ?
        AND status = 'En attente'
    ");
    $stmt->execute([$pharmacie_id]);
    $commandes = $stmt->fetch()["total"];

    // Clients
    $stmt = $pdo->prepare("
        SELECT COUNT(DISTINCT user_id) total
        FROM commande
        WHERE pharmacie_id = ?
    ");
    $stmt->execute([$pharmacie_id]);
    $clients = $stmt->fetch()["total"];

    // ===================================
    // ACTIVITÉ RÉCENTE
    // ===================================
    $stmt = $pdo->prepare("
        SELECT nom, created_at
        FROM un_produit
        WHERE pharmacie_id = ?
        ORDER BY id DESC
        LIMIT 3
    ");
    $stmt->execute([$pharmacie_id]);
    $activites = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // ===================================
    // PRODUITS POPULAIRES
    // ===================================
    $stmt = $pdo->prepare("
        SELECT nom
        FROM un_produit
        WHERE pharmacie_id = ?
        ORDER BY id DESC
        LIMIT 3
    ");
    $stmt->execute([$pharmacie_id]);
    $populaires = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // ===================================
    // ALERTES STOCK
    // ===================================
    $stmt = $pdo->prepare("
        SELECT p.nom, sp.quantity
        FROM stock_pharmacie sp
        INNER JOIN un_produit p ON p.id = sp.produit_id
        WHERE p.pharmacie_id = ?
        AND sp.quantity <= 5
        LIMIT 3
    ");
    $stmt->execute([$pharmacie_id]);
    $alertes = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,

        "stats" => [
            "produits" => intval($produits),
            "stock_faible" => intval($stock_faible),
            "commandes" => intval($commandes),
            "clients" => intval($clients),
        ],

        "activites" => $activites,
        "populaires" => $populaires,
        "alertes" => $alertes,
        "admin" => $admin,
        "pharmacy" => $pharmacy,
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>