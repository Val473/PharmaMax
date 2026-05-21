<?php
// avis_utilisateurs.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET AVIS
// --------------------
if($method == "GET") {
    if(isset($_GET['id'])) {
        // Détail avis
        $stmt = $conn->prepare("SELECT * FROM avis_utilisateurs WHERE id = ?");
        $stmt->execute([intval($_GET['id'])]);
        $avis = $stmt->fetch();
        if(!$avis){
            http_response_code(404);
            echo json_encode(["status"=>"error","message"=>"Avis introuvable"]);
            exit();
        }
        echo json_encode(["status"=>"success","avis"=>$avis]);
        exit();
    } elseif(isset($_GET['user_id'])) {
        // Avis d’un utilisateur
        $stmt = $conn->prepare("SELECT * FROM avis_utilisateurs WHERE user_id = ?");
        $stmt->execute([intval($_GET['user_id'])]);
        $avis = $stmt->fetchAll();
        echo json_encode(["status"=>"success","avis"=>$avis]);
        exit();
    } elseif(isset($_GET['pharmacie_id'])) {
        // Avis d’une pharmacie
        $stmt = $conn->prepare("SELECT au.*, u.nom AS user_nom, u.prenom AS user_prenom FROM avis_utilisateurs au INNER JOIN users u ON au.user_id = u.id WHERE au.pharmacie_id = ?");
        $stmt->execute([intval($_GET['pharmacie_id'])]);
        $avis = $stmt->fetchAll();
        echo json_encode(["status"=>"success","avis"=>$avis]);
        exit();
    } else {
        // Tous les avis
        $stmt = $conn->query("SELECT au.*, u.nom AS user_nom, u.prenom AS user_prenom, p.nom AS pharmacie_nom FROM avis_utilisateurs au INNER JOIN users u ON au.user_id = u.id INNER JOIN pharmacies p ON au.pharmacie_id = p.id");
        $avis = $stmt->fetchAll();
        echo json_encode(["status"=>"success","avis"=>$avis]);
        exit();
    }
}

// --------------------
// POST AVIS (ajouter)
// --------------------
elseif($method == "POST") {
    $user_id = $input['user_id'] ?? null;
    $pharmacie_id = $input['pharmacie_id'] ?? null;
    $note = $input['note'] ?? null;
    $commentaire = $input['commentaire'] ?? "";

    if(!$user_id || !$pharmacie_id || !$note){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"user_id, pharmacie_id et note sont requis"]);
        exit();
    }

    $stmt = $conn->prepare("INSERT INTO avis_utilisateurs (user_id, pharmacie_id, note, commentaire, date_avis) VALUES (?, ?, ?, ?, NOW())");
    $stmt->execute([$user_id, $pharmacie_id, $note, $commentaire]);

    echo json_encode(["status"=>"success","message"=>"Avis ajouté avec succès"]);
    exit();
}

// --------------------
// PUT AVIS (modifier)
// --------------------
elseif($method == "PUT" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("SELECT * FROM avis_utilisateurs WHERE id = ?");
    $stmt->execute([$id]);
    if(!$stmt->fetch()){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Avis introuvable"]);
        exit();
    }

    $fields = [];
    $values = [];
    foreach(['note','commentaire'] as $f){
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
    $stmt = $conn->prepare("UPDATE avis_utilisateurs SET ".implode(",", $fields)." WHERE id = ?");
    $stmt->execute($values);

    echo json_encode(["status"=>"success","message"=>"Avis mis à jour avec succès"]);
    exit();
}

// --------------------
// DELETE AVIS
// --------------------
elseif($method == "DELETE" && isset($_GET['id'])) {
    $id = intval($_GET['id']);
    $stmt = $conn->prepare("DELETE FROM avis_utilisateurs WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["status"=>"success","message"=>"Avis supprimé"]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>