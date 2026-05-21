<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents("php://input"), true);

// --------------------
// GET PARAMETRES
// --------------------
if ($method == "GET") {

    if (isset($_GET['user_id'])) {

        $stmt = $conn->prepare("SELECT * FROM parametres_users WHERE user_id = ?");
        $stmt->execute([$_GET['user_id']]);
        $params = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$params) {
            http_response_code(404);
            echo json_encode([
                "status" => "error",
                "message" => "Paramètres introuvables"
            ]);
            exit();
        }

        echo json_encode([
            "status" => "success",
            "parametres" => $params
        ]);
        exit();

    } else {

        $stmt = $conn->query("SELECT * FROM parametres_users");
        $params = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode([
            "status" => "success",
            "parametres" => $params
        ]);
        exit();
    }
}

// --------------------
// POST PARAMETRES
// --------------------
elseif ($method == "POST") {

    $user_id = $input['user_id'] ?? null;

    if (!$user_id) {
        http_response_code(400);
        echo json_encode([
            "status" => "error",
            "message" => "user_id requis"
        ]);
        exit();
    }

    $stmt = $conn->prepare("
        INSERT INTO parametres_users 
        (user_id, ecran_allume, mode_demo, ville_preferee, assurance, nombre_resultat, type_carte, mode_nuit, langue)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ");

    $stmt->execute([
        $user_id,
        $input['ecran_allume'] ?? 1,
        $input['mode_demo'] ?? 0,
        $input['ville_preferee'] ?? "",
        $input['assurance'] ?? "",
        $input['nombre_resultat'] ?? 10,
        $input['type_carte'] ?? "standard",
        $input['mode_nuit'] ?? 0,
        $input['langue'] ?? "fr"
    ]);

    echo json_encode([
        "status" => "success",
        "message" => "Paramètres créés"
    ]);
    exit();
}

// --------------------
// PUT PARAMETRES
// --------------------
elseif ($method == "PUT" && isset($_GET['user_id'])) {

    $user_id = $_GET['user_id'];

    $stmt = $conn->prepare("SELECT * FROM parametres_users WHERE user_id = ?");
    $stmt->execute([$user_id]);

    if (!$stmt->fetch()) {
        http_response_code(404);
        echo json_encode([
            "status" => "error",
            "message" => "Paramètres introuvables"
        ]);
        exit();
    }

    $fields = [];
    $values = [];

    $allowed = [
        'ecran_allume',
        'mode_demo',
        'ville_preferee',
        'assurance',
        'nombre_resultat',
        'type_carte',
        'mode_nuit',
        'langue'
    ];

    foreach ($allowed as $f) {
        if (isset($input[$f])) {
            $fields[] = "$f = ?";
            $values[] = $input[$f];
        }
    }

    if (empty($fields)) {
        http_response_code(400);
        echo json_encode([
            "status" => "error",
            "message" => "Aucun champ à modifier"
        ]);
        exit();
    }

    $values[] = $user_id;

    $stmt = $conn->prepare("
        UPDATE parametres_users 
        SET " . implode(",", $fields) . " 
        WHERE user_id = ?
    ");

    $stmt->execute($values);

    echo json_encode([
        "status" => "success",
        "message" => "Paramètres mis à jour"
    ]);
    exit();
}

// --------------------
else {
    http_response_code(400);
    echo json_encode([
        "status" => "error",
        "message" => "Action non reconnue"
    ]);
    exit();
}
?>