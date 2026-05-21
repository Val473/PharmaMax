<?php

header("Content-Type: application/json");

require_once("../db.php");

$data = json_decode(file_get_contents("php://input"), true);

try {

    $adminId = $data["admin_id"];

    $newPassword =
        password_hash(
            $data["password"],
            PASSWORD_DEFAULT
        );

    $stmt = $pdo->prepare("

        UPDATE users
        SET mot_de_passe = ?
        WHERE id = ?

    ");

    $stmt->execute([

        $newPassword,
        $adminId

    ]);

    echo json_encode([

        "success" => true,
        "message" => "Mot de passe modifié"
    ]);

} catch(Exception $e) {

    echo json_encode([

        "success" => false,
        "message" => $e->getMessage()
    ]);
}