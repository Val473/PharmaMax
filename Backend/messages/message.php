<?php
// message.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET MESSAGES
// --------------------
if($method == "GET") {
    if(isset($_GET['conversation_id'])) {
        // Messages d'une conversation
        $stmt = $conn->prepare("SELECT m.*, u.nom AS expediteur_nom, u.prenom AS expediteur_prenom FROM message m INNER JOIN users u ON m.expediteur_id = u.id WHERE m.conversation_id = ? ORDER BY m.date_envoi ASC");
        $stmt->execute([intval($_GET['conversation_id'])]);
        $messages = $stmt->fetchAll();
        echo json_encode(["status"=>"success","messages"=>$messages]);
        exit();
    } else {
        // Tous les messages
        $stmt = $conn->query("SELECT m.*, u.nom AS expediteur_nom, u.prenom AS expediteur_prenom, c.id AS conversation_id FROM message m INNER JOIN users u ON m.expediteur_id = u.id INNER JOIN conversation c ON m.conversation_id = c.id ORDER BY m.date_envoi ASC");
        $messages = $stmt->fetchAll();
        echo json_encode(["status"=>"success","messages"=>$messages]);
        exit();
    }
}

// --------------------
// POST MESSAGE (envoyer)
// --------------------
elseif($method == "POST") {
    $conversation_id = $input['conversation_id'] ?? null;
    $expediteur_id = $input['expediteur_id'] ?? null;
    $message_text = $input['message'] ?? null;

    if(!$conversation_id || !$expediteur_id || !$message_text){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"conversation_id, expediteur_id et message sont requis"]);
        exit();
    }

    $stmt = $conn->prepare("INSERT INTO message (conversation_id, expediteur_id, message, date_envoi) VALUES (?, ?, ?, NOW())");
    $stmt->execute([$conversation_id, $expediteur_id, $message_text]);

    echo json_encode(["status"=>"success","message"=>"Message envoyé avec succès"]);
    exit();
}

// --------------------
// DELETE MESSAGE
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("DELETE FROM message WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Message supprimé"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>