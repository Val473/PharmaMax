<?php
// notification.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET NOTIFICATIONS
// --------------------
if($method == "GET") {
    if(isset($_GET['user_id'])) {
        $stmt = $conn->prepare("SELECT * FROM notification WHERE user_id = ? ORDER BY date_notification DESC");
        $stmt->execute([intval($_GET['user_id'])]);
        $notifications = $stmt->fetchAll();
        echo json_encode(["status"=>"success","notifications"=>$notifications]);
        exit();
    } else {
        // Toutes les notifications
        $stmt = $conn->query("SELECT * FROM notification ORDER BY date_notification DESC");
        $notifications = $stmt->fetchAll();
        echo json_encode(["status"=>"success","notifications"=>$notifications]);
        exit();
    }
}

// --------------------
// POST NOTIFICATION (ajouter)
// --------------------
elseif($method == "POST") {
    $user_id = $input['user_id'] ?? null;
    $message = $input['message'] ?? null;
    $type = $input['type'] ?? "info";
    $lu = $input['lu'] ?? 0;

    if(!$user_id || !$message){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"user_id et message requis"]);
        exit();
    }

    $stmt = $conn->prepare("INSERT INTO notification (user_id, message, type, lu, date_notification) VALUES (?, ?, ?, ?, NOW())");
    $stmt->execute([$user_id, $message, $type, $lu]);

    echo json_encode(["status"=>"success","message"=>"Notification ajoutée"]);
    exit();
}

// --------------------
// PUT NOTIFICATION (mettre à jour lu)
// --------------------
elseif($method == "PUT" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("SELECT * FROM notification WHERE id = ?");
    $stmt->execute([$id]);
    if(!$stmt->fetch()){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Notification introuvable"]);
        exit();
    }

    $lu = $input['lu'] ?? null;
    if($lu === null){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Champ lu requis"]);
        exit();
    }

    $stmt = $conn->prepare("UPDATE notification SET lu = ? WHERE id = ?");
    $stmt->execute([$lu, $id]);

    echo json_encode(["status"=>"success","message"=>"Notification mise à jour"]);
    exit();
}

// --------------------
// DELETE NOTIFICATION
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("DELETE FROM notification WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Notification supprimée"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>