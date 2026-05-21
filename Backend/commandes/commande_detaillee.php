<?php
// commande_detaillee.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET DETAILS DE COMMANDE
// --------------------
if($method == "GET") {
    if(isset($_GET['commande_id'])) {
        $commande_id = intval($_GET['commande_id']);
        $stmt = $pdo->prepare("SELECT cd.*, p.nom AS produit_nom FROM commande_detaillee cd INNER JOIN produits p ON cd.produit_id = p.id WHERE cd.commande_id = ?");
        $stmt->execute([$commande_id]);
        $details = $stmt->fetchAll();
        echo json_encode(["status"=>"success","details"=>$details]);
        exit();
    } else {
        // Tous les détails
        $stmt = $pdo->query("SELECT cd.*, p.nom AS produit_nom FROM commande_detaillee cd INNER JOIN produits p ON cd.produit_id = p.id");
        $details = $stmt->fetchAll();
        echo json_encode(["status"=>"success","details"=>$details]);
        exit();
    }
}

// --------------------
// POST DETAIL DE COMMANDE (ajouter)
// --------------------
elseif($method == "POST") {
    $commande_id = $input['commande_id'] ?? null;
    $produit_id = $input['produit_id'] ?? null;
    $quantity = $input['quantity'] ?? null;
    $price = $input['price'] ?? null;

    if(!$commande_id || !$produit_id || !$quantity || !$price){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Tous les champs sont requis"]);
        exit();
    }

    $stmt = $pdo->prepare("INSERT INTO commande_detaillee (commande_id, produit_id, quantity, price) VALUES (?, ?, ?, ?)");
    $stmt->execute([$commande_id, $produit_id, $quantity, $price]);

    echo json_encode(["status"=>"success","message"=>"Détail ajouté à la commande"]);
    exit();
}

// --------------------
// PUT DETAIL DE COMMANDE (modifier)
// --------------------
elseif($method == "PUT" && isset($_GET['id'])) {
    $id = intval($_GET['id']);

    $stmt = $pdo->prepare("SELECT * FROM commande_detaillee WHERE id = ?");
    $stmt->execute([$id]);
    if(!$stmt->fetch()){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Détail introuvable"]);
        exit();
    }

    $fields = [];
    $values = [];
    foreach(['quantity','price'] as $f){
        if(isset($input[$f])){
            $fields[] = "$f = ?";
            $values[] = $input[$f];
        }
    }
    if(empty($fields)){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Aucun champ à modifier"]);
        exit();
    }

    $values[] = $id;
    $stmt = $pdo->prepare("UPDATE commande_detaillee SET ".implode(",", $fields)." WHERE id = ?");
    $stmt->execute($values);

    echo json_encode(["status"=>"success","message"=>"Détail de commande mis à jour"]);
    exit();
}

// --------------------
// DELETE DETAIL DE COMMANDE
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $pdo->prepare("DELETE FROM commande_detaillee WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Détail de commande supprimé"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>