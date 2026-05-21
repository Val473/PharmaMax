<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Allow-Headers: Content-Type");

require_once("../db.php");

$data = json_decode(file_get_contents("php://input"), true);

try {

    // =========================
    // RECUPERATION DATA
    // =========================

    $admin_id = intval($data["admin_id"] ?? 0);

    $nom = trim($data["nom"] ?? "");

    $categorie = trim($data["categorie"] ?? "");

    $prix = floatval($data["prix"] ?? 0);

    $stock = intval($data["stock"] ?? 0);

    $description = trim($data["description"] ?? "");

    $expiration_date = $data["expiration_date"] ?? null;

    // =========================
    // VALIDATION
    // =========================

    if (
        !$admin_id ||
        !$nom ||
        !$categorie ||
        !$prix
    ) {

        echo json_encode([
            "success" => false,
            "message" => "Champs obligatoires manquants"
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

    $pharmacyData = $pharmacy->fetch(PDO::FETCH_ASSOC);

    if (!$pharmacyData) {

        echo json_encode([
            "success" => false,
            "message" => "Pharmacie introuvable"
        ]);

        exit;
    }

    $pharmacie_id = $pharmacyData["id"];

    // =========================
    // CATEGORIE
    // =========================

    $cat = $pdo->prepare("
        SELECT id
        FROM categories
        WHERE nom = ?
        LIMIT 1
    ");

    $cat->execute([$categorie]);

    $catData = $cat->fetch(PDO::FETCH_ASSOC);

    if (!$catData) {

        echo json_encode([
            "success" => false,
            "message" => "Catégorie introuvable"
        ]);

        exit;
    }

    $categorie_id = $catData["id"];

    // =========================
    // VERIFIER DOUBLON
    // =========================

    $check = $pdo->prepare("
        SELECT id
        FROM un_produit
        WHERE pharmacie_id = ?
        AND nom = ?
        LIMIT 1
    ");

    $check->execute([
        $pharmacie_id,
        $nom
    ]);

    if ($check->rowCount() > 0) {

        echo json_encode([
            "success" => false,
            "message" => "Produit déjà enregistré"
        ]);

        exit;
    }

    // =========================
    // INSERT PRODUIT
    // =========================

    $insert = $pdo->prepare("
        INSERT INTO un_produit
        (
            pharmacie_id,
            categorie_id,
            nom,
            description,
            prix,
            expiration_date,
            disponible,
            created_at
        )

        VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
    ");

    $insert->execute([
        $pharmacie_id,
        $categorie_id,
        $nom,
        $description,
        $prix,
        $expiration_date,
        1
    ]);

    $produit_id = $pdo->lastInsertId();

    // =========================
    // INSERT STOCK
    // =========================

    $stockInsert = $pdo->prepare("
        INSERT INTO stock_pharmacie
        (
            produit_id,
            quantity,
            updated_at
        )

        VALUES (?, ?, NOW())
    ");

    $stockInsert->execute([
        $produit_id,
        $stock
    ]);

    // =========================
    // SUCCESS
    // =========================

    echo json_encode([
        "success" => true,
        "message" => "Produit ajouté avec succès"
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>