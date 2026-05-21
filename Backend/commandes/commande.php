<?php
// commande.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET COMMANDES
// --------------------
if($method == "GET") {
    if(isset($_GET['id'])) {
        // Détail commande
        $stmt = $pdo->prepare("SELECT * FROM commande WHERE id = ?");
        $stmt->execute([intval($_GET['id'])]);
        $commande = $stmt->fetch();
        if(!$commande){
            http_response_code(404);
            echo json_encode(["status"=>"error","message"=>"Commande introuvable"]);
            exit();
        }
        echo json_encode(["status"=>"success","commande"=>$commande]);
        exit();
    } elseif(isset($_GET['user_id'])) {
        // Commandes d'un utilisateur
        $stmt = $pdo->prepare("SELECT * FROM commande WHERE user_id = ?");
        $stmt->execute([intval($_GET['user_id'])]);
        $commandes = $stmt->fetchAll();
        echo json_encode(["status"=>"success","commandes"=>$commandes]);
        exit();
    } elseif(isset($_GET['pharmacie_id'])) {
        // Commandes d'une pharmacie
        $stmt = $pdo->prepare("SELECT * FROM commande WHERE pharmacie_id = ?");
        $stmt->execute([intval($_GET['pharmacie_id'])]);
        $commandes = $stmt->fetchAll();
        echo json_encode(["status"=>"success","commandes"=>$commandes]);
        exit();
    } else {
        // Toutes les commandes
        $stmt = $pdo->query("SELECT * FROM commande");
        $commandes = $stmt->fetchAll();
        echo json_encode(["status"=>"success","commandes"=>$commandes]);
        exit();
    }
}

// --------------------
// POST COMMANDE (ajouter)
// --------------------
elseif($method == "POST") {
    $user_id = $input['user_id'] ?? null;
    $pharmacie_id = $input['pharmacie_id'] ?? null;
    $status = $input['status'] ?? "en_attente";

    if(!$user_id || !$pharmacie_id){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"user_id et pharmacie_id sont requis"]);
        exit();
    }

    $stmt = $pdo->prepare("INSERT INTO commande (user_id, pharmacie_id, status, date_commande) VALUES (?, ?, ?, NOW())");
    $stmt->execute([$user_id, $pharmacie_id, $status]);

    $commande_id = $pdo->lastInsertId();

    echo json_encode(["status"=>"success","message"=>"Commande créée avec succès","commande_id"=>$commande_id]);
    exit();
}

// --------------------
// PUT COMMANDE (modifier statut)
// --------------------
elseif($method == "PUT" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $status = $input['status'] ?? null;

    if(!$status){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Le statut est requis"]);
        exit();
    }

    // Vérifier existence
    $stmt = $pdo->prepare("SELECT * FROM commande WHERE id = ?");
    $stmt->execute([$id]);
    if(!$stmt->fetch()){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Commande introuvable"]);
        exit();
    }

    $stmt = $pdo->prepare("UPDATE commande SET status = ? WHERE id = ?");
    $stmt->execute([$status, $id]);

    echo json_encode(["status"=>"success","message"=>"Commande mise à jour avec succès"]);
    exit();
}

// --------------------
// DELETE COMMANDE
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $pdo->prepare("DELETE FROM commande WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Commande supprimée avec succès"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>