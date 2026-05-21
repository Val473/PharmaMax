<?php

include "../.php";

$id = $_POST['id'];

$statement = $pdo->prepare("DELETE FROM pharmacie_garde WHERE id = ?");
$statement->execute([$id]);

echo json_encode([
    "success" => true,
    "message" => "Jour supprimé"
]);

