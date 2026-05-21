<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST");

require_once("../db.php");

$data = json_decode(file_get_contents("php://input"), true);

try {

    $id = intval($data["id"] ?? 0);

    $nom = trim($data["nom"] ?? "");
    $prix = trim($data["prix"] ?? "");
    $description = trim($data["description"] ?? "");
    $categorie_id = intval($data["categorie_id"] ?? 0);
    $expiration_date = $data["expiration_date"] ?? null;

    if (!$id) {

        echo json_encode([
            "success" => false,
            "message" => "Produit invalide"
        ]);

        exit;
    }

    $stmt = $pdo->prepare("

        UPDATE un_produit SET

            nom = ?,
            prix = ?,
            description = ?,
            categorie_id = ?,
            expiration_date = ?

        WHERE id = ?

    ");

    $stmt->execute([

        $nom,
        $prix,
        $description,
        $categorie_id,
        $expiration_date,
        $id

    ]);

    echo json_encode([
        "success" => true,
        "message" => "Produit modifié"
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}