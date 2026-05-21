<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once("../db.php");

try {

    $commande_id =
        intval($_GET["commande_id"] ?? 0);

    // =========================
    // INFOS COMMANDE
    // =========================

    $cmd = $pdo->prepare("

        SELECT

            c.id,
            c.total,
            c.date_commande,
            c.status,

            u.nom,
            u.prenom,
            u.telephone,

            p.nom AS pharmacie_nom,
            p.adresse

        FROM commande c

        INNER JOIN users u
            ON u.id = c.user_id

        INNER JOIN pharmacies p
            ON p.id = c.pharmacie_id

        WHERE c.id = ?

    ");

    $cmd->execute([$commande_id]);

    $commande = $cmd->fetch(PDO::FETCH_ASSOC);

    if (!$commande) {

        echo json_encode([
            "success" => false,
            "message" => "Commande introuvable"
        ]);

        exit;
    }

    // =========================
    // PRODUITS
    // =========================

    $items = $pdo->prepare("

        SELECT

            d.quantity,
            d.prix,

            pr.nom

        FROM commande_detaillee d

        INNER JOIN un_produit pr
            ON pr.id = d.produit_id

        WHERE d.commande_id = ?

    ");

    $items->execute([$commande_id]);

    $produits =
        $items->fetchAll(PDO::FETCH_ASSOC);

    // =========================
    // TOTAL LIGNE
    // =========================

    $total = 0;

    foreach ($produits as $p) {

        $total +=
            $p["quantity"] * $p["prix"];
    }

    echo json_encode([

        "success" => true,

        "commande" => $commande,

        "produits" => $produits,

        "total" => $total
    ]);

} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" => $e->getMessage()
    ]);
}