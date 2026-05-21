<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once '../db.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

try {


// =======================
// GET RESERVATIONS
// =======================
if ($method == "GET") {

    if (isset($_GET['id'])) {

        $stmt = $conn->prepare("SELECT * FROM reservation WHERE id = ?");
        $stmt->execute([intval($_GET['id'])]);
        $data = $stmt->fetch();

        if (!$data) {
            http_response_code(404);
            echo json_encode(["status" => "error", "message" => "Réservation introuvable"]);
            exit();
        }

        echo json_encode(["status" => "success", "reservation" => $data]);
        exit();
    }

    if (isset($_GET['user_id'])) {

        $stmt = $conn->prepare("
            SELECT 
    r.*,
    p.nom AS produit_nom,
    ph.nom AS pharmacie_nom,
    ph.ville,
    ph.latitude,
    ph.longitude,
    ph.telephone
FROM reservation r
JOIN produits p ON p.id = r.produit_id
JOIN pharmacies ph ON ph.id = r.pharmacie_id
WHERE r.user_id = ?
ORDER BY r.date_reservation DESC");

        $stmt->execute([intval($_GET['user_id'])]);
        $data = $stmt->fetchAll();

        echo json_encode(["status" => "success", "reservations" => $data]);
        exit();
    }

    if (isset($_GET['pharmacie_id'])) {

        $stmt = $conn->prepare("
            SELECT r.*, p.nom AS produit_nom
            FROM reservation r
            JOIN produits p ON p.id = r.produit_id
            WHERE r.pharmacie_id = ?
            ORDER BY r.date_reservation DESC
        ");

        $stmt->execute([intval($_GET['pharmacie_id'])]);
        $data = $stmt->fetchAll();

        echo json_encode(["status" => "success", "reservations" => $data]);
        exit();
    }

    $stmt = $conn->query("SELECT * FROM reservation ORDER BY date_reservation DESC");
    $data = $stmt->fetchAll();

    echo json_encode(["status" => "success", "reservations" => $data]);
    exit();
}


// =======================
// POST RESERVATION (SMART)
// =======================
elseif ($method == "POST") {

    $user_id = $input['user_id'] ?? null;
    $produit_id = $input['produit_id'] ?? null;
    $quantity = $input['quantity'] ?? 1;

    if (!$user_id || !$produit_id) {
        http_response_code(400);
        echo json_encode(["status" => "error", "message" => "user_id et produit_id requis"]);
        exit();
    }

    // 🔍 1. récupérer produit
    $stmt = $conn->prepare("
        SELECT * FROM produits WHERE id = ?
    ");
    $stmt->execute([$produit_id]);
    $produit = $stmt->fetch();

    if (!$produit) {
        echo json_encode(["status" => "error", "message" => "Produit introuvable"]);
        exit();
    }

    // 📦 2. vérifier stock
    if ($produit['stock'] < $quantity) {
        echo json_encode(["status" => "error", "message" => "Stock insuffisant"]);
        exit();
    }

    $pharmacie_id = $produit['pharmacie_id'];
    $price = $produit['price'];

    // 📥 3. créer réservation
    $stmt = $conn->prepare("
        INSERT INTO reservation
        (user_id, pharmacie_id, produit_id, quantity, price, statut, date_reservation, date_expiration)
        VALUES (?, ?, ?, ?, ?, 'en_attente', NOW(), DATE_ADD(NOW(), INTERVAL 3 DAY))
    ");

    $stmt->execute([
        $user_id,
        $pharmacie_id,
        $produit_id,
        $quantity,
        $price
    ]);

    // 📉 4. réduire stock
    $stmt = $conn->prepare("
        UPDATE produits SET stock = stock - ? WHERE id = ?
    ");
    $stmt->execute([$quantity, $produit_id]);

    echo json_encode([
        "status" => "success",
        "message" => "Réservation effectuée",
        "pharmacie_id" => $pharmacie_id
    ]);

    exit();
}


// =======================
// PUT RESERVATION
// =======================
elseif ($method == "PUT" && isset($_GET['id'])) {

    $id = intval($_GET['id']);

    $stmt = $conn->prepare("SELECT * FROM reservation WHERE id = ?");
    $stmt->execute([$id]);

    if (!$stmt->fetch()) {
        echo json_encode(["status" => "error", "message" => "Réservation introuvable"]);
        exit();
    }

    $fields = [];
    $values = [];

    foreach (['quantity', 'statut'] as $f) {
        if (isset($input[$f])) {
            $fields[] = "$f = ?";
            $values[] = $input[$f];
        }
    }

    if (empty($fields)) {
        echo json_encode(["status" => "error", "message" => "Aucun champ à modifier"]);
        exit();
    }

    $values[] = $id;

    $stmt = $conn->prepare("
        UPDATE reservation SET " . implode(",", $fields) . " WHERE id = ?
    ");

    $stmt->execute($values);

    echo json_encode(["status" => "success", "message" => "Réservation mise à jour"]);
    exit();
}


// =======================
// DELETE RESERVATION
// =======================
elseif ($method == "DELETE" && isset($_GET['id'])) {

    $id = intval($_GET['id']);

    $stmt = $conn->prepare("DELETE FROM reservation WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status" => "success", "message" => "Réservation supprimée"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Action non reconnue"]);
}

} catch (Exception $e) {
    echo json_encode([
        "status" => "error",
        "message" => $e->getMessage()
    ]);
}
?>