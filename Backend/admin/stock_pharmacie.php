<?php
// stock_pharmacie.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once '../db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET STOCK
// --------------------
if($method == "GET") {
    if(isset($_GET['pharmacie_id']) && isset($_GET['produit_id'])) {
        // Stock spécifique d'un produit dans une pharmacie
        $stmt = $conn->prepare("SELECT * FROM stock_pharmacie WHERE pharmacie_id = ? AND produit_id = ?");
        $stmt->execute([intval($_GET['pharmacie_id']), intval($_GET['produit_id'])]);
        $stock = $stmt->fetch();
        if(!$stock){
            http_response_code(404);
            echo json_encode(["status"=>"error","message"=>"Stock introuvable"]);
            exit();
        }
        echo json_encode(["status"=>"success","stock"=>$stock]);
        exit();
    } elseif(isset($_GET['pharmacie_id'])) {
        // Tous les stocks d'une pharmacie
        $stmt = $conn->prepare("SELECT sp.*, p.nom AS produit_nom FROM stock_pharmacie sp INNER JOIN produits p ON sp.produit_id = p.id WHERE sp.pharmacie_id = ?");
        $stmt->execute([intval($_GET['pharmacie_id'])]);
        $stocks = $stmt->fetchAll();
        echo json_encode(["status"=>"success","stocks"=>$stocks]);
        exit();
    } else {
        // Tous les stocks
        $stmt = $conn->query("SELECT sp.*, p.nom AS produit_nom, ph.nom AS pharmacie_nom FROM stock_pharmacie sp INNER JOIN produits p ON sp.produit_id = p.id INNER JOIN pharmacies ph ON sp.pharmacie_id = ph.id");
        $stocks = $stmt->fetchAll();
        echo json_encode(["status"=>"success","stocks"=>$stocks]);
        exit();
    }
}

// --------------------
// POST STOCK (ajouter)
// --------------------
elseif($method == "POST") {
    $pharmacie_id = $input['pharmacie_id'] ?? null;
    $produit_id = $input['produit_id'] ?? null;
    $price = $input['price'] ?? null;
    $quantity = $input['quantity'] ?? null;
    $disponible = $input['disponible'] ?? 1;

    if(!$pharmacie_id || !$produit_id || !$price || !$quantity){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Tous les champs obligatoires sont requis"]);
        exit();
    }

    $stmt = $conn->prepare("INSERT INTO stock_pharmacie (pharmacie_id, produit_id, price, quantity, disponible) VALUES (?, ?, ?, ?, ?)");
    $stmt->execute([$pharmacie_id, $produit_id, $price, $quantity, $disponible]);

    echo json_encode(["status"=>"success","message"=>"Stock ajouté avec succès"]);
    exit();
}

// --------------------
// PUT STOCK (modifier)
// --------------------
elseif($method == "PUT" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("SELECT * FROM stock_pharmacie WHERE id = ?");
    $stmt->execute([$id]);
    if(!$stmt->fetch()){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Stock introuvable"]);
        exit();
    }

    $fields = [];
    $values = [];
    foreach(['price','quantity','disponible'] as $f){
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
    $stmt = $conn->prepare("UPDATE stock_pharmacie SET ".implode(",", $fields)." WHERE id = ?");
    $stmt->execute($values);

    echo json_encode(["status"=>"success","message"=>"Stock mis à jour avec succès"]);
    exit();
}

// --------------------
// DELETE STOCK
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("DELETE FROM stock_pharmacie WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Stock supprimé"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>