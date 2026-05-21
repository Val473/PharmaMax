<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    // =========================================
    // RECUPERATION DATA
    // =========================================

    $data = $_POST;

    // Flutter Web peut envoyer du JSON
    if (empty($data)) {

        $json = file_get_contents("php://input");

        $data = json_decode($json, true);
    }

    // =========================================
    // VARIABLES
    // =========================================

    $nom = $data["nom"] ?? null;
    $adresse = $data["adresse"] ?? null;
    $ville = $data["ville"] ?? null;
    $telephone = $data["telephone"] ?? null;
    $email = $data["email"] ?? null;
    $latitude = $data["latitude"] ?? null;
    $longitude = $data["longitude"] ?? null;
    $proprietaire = $data["proprietaire"] ?? null;
    $is_garde = $data["is_garde"] ?? 0;
    $admin_id = $data["admin_id"] ?? null;

    // =========================================
    // VALIDATION
    // =========================================

    if (
        empty($nom) ||
        empty($adresse) ||
        empty($ville) ||
        empty($admin_id)
    ) {

        echo json_encode([
            "success" => false,
            "message" => "Données manquantes"
        ]);

        exit;
    }

    // =========================================
    // CHECK EXISTE
    // =========================================

    $check = $pdo->prepare("
        SELECT id
        FROM pharmacies
        WHERE admin_id = ?
        LIMIT 1
    ");

    $check->execute([$admin_id]);

    if ($check->fetch()) {

        echo json_encode([
            "success" => false,
            "message" => "Cette pharmacie existe déjà"
        ]);

        exit;
    }

    // =========================================
    // INSERT
    // =========================================

    $stmt = $pdo->prepare("
        INSERT INTO pharmacies(
            nom,
            adresse,
            ville,
            telephone,
            email,
            latitude,
            longitude,
            proprietaire,
            is_garde,
            admin_id
        )
        VALUES(
            ?,?,?,?,?,?,?,?,?,?
        )
    ");

    $stmt->execute([

        $nom,
        $adresse,
        $ville,
        $telephone,
        $email,
        $latitude,
        $longitude,
        $proprietaire,
        $is_garde,
        $admin_id
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Pharmacie créée avec succès",
        "pharmacy_id" => $pdo->lastInsertId()
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}