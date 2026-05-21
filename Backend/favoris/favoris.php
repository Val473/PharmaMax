<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "../db.php";

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);


// =====================
// GET FAVORIS PHARMACIES
// =====================
if ($method == "GET") {

    $user_id = $_GET['user_id'] ?? null;

    $stmt = $conn->prepare("
        SELECT f.*, p.nom, p.ville, p.latitude, p.longitude, p.telephone
        FROM favoris f
        JOIN pharmacies p ON p.id = f.pharmacie_id
        WHERE f.user_id = ?
    ");

    $stmt->execute([$user_id]);

    echo json_encode([
        "status" => "success",
        "favoris" => $stmt->fetchAll()
    ]);
    exit();
}


// =====================
// ADD FAVORI
// =====================
$user_id = intval($input['user_id'] ?? 0);
$pharmacie_id = intval($input['pharmacie_id'] ?? 0);

if (!$user_id || !$pharmacie_id) {
    echo json_encode([
        "status" => "error",
        "message" => "Données manquantes",
        "debug" => $input
    ]);
    exit();
}

// INSERT
$stmt = $conn->prepare("
INSERT INTO favoris (user_id, pharmacie_id)
VALUES (?, ?)
");

$ok = $stmt->execute([$user_id, $pharmacie_id]);

echo json_encode([
    "status" => $ok ? "success" : "error",
    "message" => $ok ? "Ajouté aux favoris" : "Erreur insertion"
]);
exit();


// =====================
// DELETE FAVORI
// =====================
if ($method == "DELETE") {

    $id = $_GET['id'];

    $stmt = $conn->prepare("DELETE FROM favoris WHERE id=?");
    $stmt->execute([$id]);

    echo json_encode([
        "status" => "success",
        "message" => "Supprimé"
    ]);
    exit();
}
?>