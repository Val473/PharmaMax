<?php
header("Content-Type: application/json");
require_once("../db.php");

$data = json_decode(file_get_contents("php://input"), true);

$admin_id = $data["admin_id"] ?? 0;
$token = $data["token"] ?? "";

$stmt = $pdo->prepare(
"SELECT id FROM session
WHERE admin_id=? AND token=?"
);

$stmt->execute([
    $admin_id,
    $token
]);

if ($stmt->fetch()) {
    echo json_encode([
        "success"=>true
    ]);
} else {
    echo json_encode([
        "success"=>false
    ]);
}