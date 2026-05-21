<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    $admin_id = $_POST["admin_id"];

    $nom = $_POST["nom"];

    $email = $_POST["email"];

    $telephone = $_POST["telephone"];

    $adresse = $_POST["adresse"];

    /// VERIFIER SI EXISTE

    $check = $pdo->prepare("
        SELECT id
        FROM profile
        WHERE admin_id = ?
    ");

    $check->execute([$admin_id]);

    $exist = $check->fetch();

    /// UPDATE

    if ($exist) {

        $stmt = $pdo->prepare("
            UPDATE profile
            SET
                nom = ?,
                email = ?,
                telephone = ?,
                adresse = ?
            WHERE admin_id = ?
        ");

        $stmt->execute([
            $nom,
            $email,
            $telephone,
            $adresse,
            $admin_id
        ]);

    } else {

        /// INSERT

        $stmt = $pdo->prepare("
            INSERT INTO profile (
                admin_id,
                nom,
                email,
                telephone,
                adresse
            )
            VALUES (?, ?, ?, ?, ?)
        ");

        $stmt->execute([
            $admin_id,
            $nom,
            $email,
            $telephone,
            $adresse
        ]);
    }

    echo json_encode([
        "success" => true,
        "message" => "Profil mis à jour"
    ]);

} catch(Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}