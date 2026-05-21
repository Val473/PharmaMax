<?php
// conversation.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET CONVERSATIONS
// --------------------
if($method == "GET") {
    if(isset($_GET['id'])) {
        // Détail conversation
        $stmt = $conn->prepare("SELECT * FROM conversation WHERE id = ?");
        $stmt->execute([intval($_GET['id'])]);
        $conversation = $stmt->fetch();
        if(!$conversation){
            http_response_code(404);
            echo json_encode(["status"=>"error","message"=>"Conversation introuvable"]);
            exit();
        }
        echo json_encode(["status"=>"success","conversation"=>$conversation]);
        exit();
    } elseif(isset($_GET['user_id'])) {
        // Conversations d’un utilisateur
        $stmt = $conn->prepare("SELECT c.*, u.nom AS user_nom, u.prenom AS user_prenom, p.nom AS pharmacien_nom FROM conversation c INNER JOIN users u ON c.user_id = u.id INNER JOIN users p ON c.pharmacien_id = p.id WHERE c.user_id = ?");
        $stmt->execute([intval($_GET['user_id'])]);
        $conversations = $stmt->fetchAll();
        echo json_encode(["status"=>"success","conversations"=>$conversations]);
        exit();
    } elseif(isset($_GET['pharmacien_id'])) {
        // Conversations d’un pharmacien
        $stmt = $conn->prepare("SELECT c.*, u.nom AS user_nom, u.prenom AS user_prenom, p.nom AS pharmacien_nom FROM conversation c INNER JOIN users u ON c.user_id = u.id INNER JOIN users p ON c.pharmacien_id = p.id WHERE c.pharmacien_id = ?");
        $stmt->execute([intval($_GET['pharmacien_id'])]);
        $conversations = $stmt->fetchAll();
        echo json_encode(["status"=>"success","conversations"=>$conversations]);
        exit();
    } else {
        // Toutes les conversations
        $stmt = $conn->query("SELECT c.*, u.nom AS user_nom, u.prenom AS user_prenom, p.nom AS pharmacien_nom FROM conversation c INNER JOIN users u ON c.user_id = u.id INNER JOIN users p ON c.pharmacien_id = p.id");
        $conversations = $stmt->fetchAll();
        echo json_encode(["status"=>"success","conversations"=>$conversations]);
        exit();
    }
}

// --------------------
// POST CONVERSATION (ajouter)
// --------------------
elseif($method == "POST") {
    $user_id = $input['user_id'] ?? null;
    $pharmacien_id = $input['pharmacien_id'] ?? null;

    if(!$user_id || !$pharmacien_id){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"user_id et pharmacien_id requis"]);
        exit();
    }

    // Vérifier si conversation existe déjà
    $stmt = $conn->prepare("SELECT * FROM conversation WHERE user_id = ? AND pharmacien_id = ?");
    $stmt->execute([$user_id, $pharmacien_id]);
    if($stmt->fetch()){
        echo json_encode(["status"=>"success","message"=>"Conversation déjà existante"]);
        exit();
    }

    $stmt = $conn->prepare("INSERT INTO conversation (user_id, pharmacien_id, date_created) VALUES (?, ?, NOW())");
    $stmt->execute([$user_id, $pharmacien_id]);

    $conversation_id = $conn->lastInsertId();
    echo json_encode(["status"=>"success","message"=>"Conversation créée","conversation_id"=>$conversation_id]);
    exit();
}

// --------------------
// DELETE CONVERSATION
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("DELETE FROM conversation WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Conversation supprimée"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>