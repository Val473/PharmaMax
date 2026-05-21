<?php
// ordonnance.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once '../db.php';

// Pour upload d'image
$upload_dir = "uploads/ordonnances/";

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET ORDONNANCES
// --------------------
if($method == "GET") {
    if(isset($_GET['id'])) {
        $stmt = $conn->prepare("SELECT * FROM ordonnance WHERE id = ?");
        $stmt->execute([intval($_GET['id'])]);
        $ordonnance = $stmt->fetch();
        if(!$ordonnance){
            http_response_code(404);
            echo json_encode(["status"=>"error","message"=>"Ordonnance introuvable"]);
            exit();
        }
        echo json_encode(["status"=>"success","ordonnance"=>$ordonnance]);
        exit();
    } elseif(isset($_GET['user_id'])) {
        $stmt = $conn->prepare("SELECT * FROM ordonnance WHERE user_id = ?");
        $stmt->execute([intval($_GET['user_id'])]);
        $ordonnances = $stmt->fetchAll();
        echo json_encode(["status"=>"success","ordonnances"=>$ordonnances]);
        exit();
    } elseif(isset($_GET['pharmacie_id'])) {
        $stmt = $conn->prepare("SELECT * FROM ordonnance WHERE pharmacie_id = ?");
        $stmt->execute([intval($_GET['pharmacie_id'])]);
        $ordonnances = $stmt->fetchAll();
        echo json_encode(["status"=>"success","ordonnances"=>$ordonnances]);
        exit();
    } else {
        $stmt = $conn->query("SELECT * FROM ordonnance");
        $ordonnances = $stmt->fetchAll();
        echo json_encode(["status"=>"success","ordonnances"=>$ordonnances]);
        exit();
    }
}

// --------------------
// POST ORDONNANCE (ajouter)
// --------------------
elseif($method == "POST") {
    $user_id = $input['user_id'] ?? null;
    $pharmacie_id = $input['pharmacie_id'] ?? null;
    $statut = $input['statut'] ?? "en_attente";

    if(!$user_id || !$pharmacie_id){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"user_id et pharmacie_id requis"]);
        exit();
    }

    if(!isset($_FILES['image_ordonnance'])){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Fichier image_ordonnance requis"]);
        exit();
    }

    $file = $_FILES['image_ordonnance'];
    $filename = time() . "_" . basename($file['name']);
    $target_file = $upload_dir . $filename;

    if(!is_dir($upload_dir)){
        mkdir($upload_dir, 0777, true);
    }

    if(move_uploaded_file($file['tmp_name'], $target_file)){
        $stmt = $conn->prepare("INSERT INTO ordonnance (user_id, pharmacie_id, image_ordonnance, statut, date_envoi) VALUES (?, ?, ?, ?, NOW())");
        $stmt->execute([$user_id, $pharmacie_id, $target_file, $statut]);
        echo json_encode(["status"=>"success","message"=>"Ordonnance envoyée avec succès","image"=>$target_file]);
        exit();
    } else {
        http_response_code(500);
        echo json_encode(["status"=>"error","message"=>"Erreur lors de l'upload de l'image"]);
        exit();
    }
}

// --------------------
// PUT ORDONNANCE (modifier statut)
// --------------------
elseif($method == "PUT" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("SELECT * FROM ordonnance WHERE id = ?");
    $stmt->execute([$id]);
    if(!$stmt->fetch()){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Ordonnance introuvable"]);
        exit();
    }

    $statut = $input['statut'] ?? null;
    if(!$statut){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Champ statut requis"]);
        exit();
    }

    $stmt = $conn->prepare("UPDATE ordonnance SET statut = ? WHERE id = ?");
    $stmt->execute([$statut, $id]);

    echo json_encode(["status"=>"success","message"=>"Statut de l'ordonnance mis à jour"]);
    exit();
}

// --------------------
// DELETE ORDONNANCE
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("SELECT * FROM ordonnance WHERE id = ?");
    $stmt->execute([$id]);
    $ordonnance = $stmt->fetch();
    if(!$ordonnance){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Ordonnance introuvable"]);
        exit();
    }

    // Supprimer le fichier image
    if(file_exists($ordonnance['image_ordonnance'])){
        unlink($ordonnance['image_ordonnance']);
    }

    $stmt = $conn->prepare("DELETE FROM ordonnance WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Ordonnance supprimée"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>