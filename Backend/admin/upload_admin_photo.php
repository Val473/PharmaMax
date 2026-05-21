<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    $admin_id = $_POST["admin_id"];

    if (!isset($_FILES["photo"])) {

        echo json_encode([
            "success" => false,
            "message" => "Photo manquante"
        ]);

        exit;
    }

    $photo = $_FILES["photo"];

    $fileName =
        time() . "_" . $photo["name"];

    $destination =
        "../uploads/" . $fileName;

    move_uploaded_file(
        $photo["tmp_name"],
        $destination
    );

    $photoPath =
        "uploads/" . $fileName;

    $stmt = $pdo->prepare("
        UPDATE profile
        SET photo = ?
        WHERE admin_id = ?
    ");

    $stmt->execute([
        $photoPath,
        $admin_id
    ]);

    echo json_encode([
        "success" => true,
        "photo" => $photoPath
    ]);

} catch(Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}