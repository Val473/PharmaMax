<?php
// users.php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, PUT");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

// Inclure la connexion DB
require_once "db.php";

// Récupérer la méthode HTTP
$method = $_SERVER['REQUEST_METHOD'];

// Lire le JSON envoyé
$input = json_decode(file_get_contents("php://input"), true);

// ROUTES
if($method == "POST" && isset($_GET['action']) && $_GET['action'] == "register") {
    // INSCRIPTION
    $nom = $input['nom'] ?? "";
    $prenom = $input['prenom'] ?? "";
    $email = $input['email'] ?? "";
    $telephone = $input['telephone'] ?? "";
    $mot_de_passe = $input['mot_de_passe'] ?? "";
    $confirme_mot_de_passe = $input['confirme_mot_de_passe'] ?? "";
    $role = $input['role'] ?? "user";

    if(!$nom || !$prenom || !$email || !$telephone || !$mot_de_passe || !$confirme_mot_de_passe) {
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Tous les champs sont requis"]);
        exit();
    }

    if($mot_de_passe !== $confirme_mot_de_passe){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Les mots de passe ne correspondent pas"]);
        exit();
    }

    // Vérifier si email existe déjà
    $stmt = $pdo->prepare("SELECT id FROM users WHERE email = ?");
    $stmt->execute([$email]);
    if($stmt->rowCount() > 0){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Email déjà utilisé"]);
        exit();
    }

    // Hasher le mot de passe
    $password_hash = password_hash($mot_de_passe, PASSWORD_BCRYPT);

    // Insérer utilisateur
    $stmt = $pdo->prepare("INSERT INTO users (nom, prenom, email, telephone, mot_de_passe, role, date_created) VALUES (?, ?, ?, ?, ?, ?, NOW())");
    $stmt->execute([$nom, $prenom, $email, $telephone, $password_hash, $role]);

    echo json_encode(["status"=>"success","message"=>"Utilisateur enregistré avec succès"]);
    exit();
}

elseif($method == "POST" && isset($_GET['action']) && $_GET['action'] == "login") {
    // CONNEXION
    $email = $input['email'] ?? "";
    $mot_de_passe = $input['mot_de_passe'] ?? "";

    if(!$email || !$mot_de_passe){
        http_response_code(400);
        echo json_encode(["status"=>"error","message"=>"Email et mot de passe requis"]);
        exit();
    }

    $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
    $stmt->execute([$email]);
    $user = $stmt->fetch();

    if(!$user || !password_verify($mot_de_passe, $user['mot_de_passe'])){
        http_response_code(401);
        echo json_encode(["status"=>"error","message"=>"Email ou mot de passe incorrect"]);
        exit();
    }

    // Retour JSON
    unset($user['mot_de_passe']); // ne pas renvoyer le mot de passe
    echo json_encode(["status"=>"success","user"=>$user]);
    exit();
}

elseif($method == "GET" && isset($_GET['id'])) {
    // RECUPERER PROFIL UTILISATEUR
    $user_id = intval($_GET['id']);
    $stmt = $pdo->prepare("SELECT id, nom, prenom, email, telephone, role, date_created FROM users WHERE id = ?");
    $stmt->execute([$user_id]);
    $user = $stmt->fetch();

    if(!$user){
        http_response_code(404);
        echo json_encode(["status"=>"error","message"=>"Utilisateur introuvable"]);
        exit();
    }

    echo json_encode(["status"=>"success","user"=>$user]);
    exit();
}

else {
    http_response_code(400);
    echo json_encode(["status"=>"error","message"=>"Action non reconnue"]);
    exit();
}
?>