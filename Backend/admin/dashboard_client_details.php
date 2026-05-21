<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    /// =========================
    /// CHECK ID
    /// =========================

    if (!isset($_GET["id"])) {

        echo json_encode([
            "success" => false,
            "message" => "ID client manquant"
        ]);

        exit;
    }

    $id = intval($_GET["id"]);

    /// =========================
    /// CLIENT
    /// =========================

    $clientStmt = $pdo->prepare("

        SELECT
            id,
            nom,
            prenom,
            email,
            telephone,
            date_created

        FROM users

        WHERE id = ?
        AND role = 'client'

    ");

    $clientStmt->execute([$id]);

    $client =
        $clientStmt->fetch(PDO::FETCH_ASSOC);

    if (!$client) {

        echo json_encode([
            "success" => false,
            "message" => "Client introuvable"
        ]);

        exit;
    }

    /// =========================
    /// TOTAL COMMANDES
    /// =========================

    $commandeStmt = $pdo->prepare("

        SELECT COUNT(*) as total

        FROM commande

        WHERE user_id = ?

    ");

    $commandeStmt->execute([$id]);

    $totalCommandes =
        $commandeStmt->fetchColumn();

    /// =========================
    /// TOTAL DEPENSES
    /// =========================

    $depenseStmt = $pdo->prepare("

        SELECT
            COALESCE(
                SUM(
                    commande_detaillee.quantity
                    *
                    commande_detaillee.prix
                ),
                0
            ) as total

        FROM commande_detaillee

        INNER JOIN commande
        ON commande.id =
        commande_detaillee.commande_id

        WHERE commande.user_id = ?
        AND commande.status = 'confirmée'

    ");

    $depenseStmt->execute([$id]);

    $totalDepenses =
        $depenseStmt->fetchColumn();

    /// =========================
    /// VIP
    /// =========================

    $vip =
        $totalDepenses >= 50000
        ? "VIP"
        : "Standard";

    /// =========================
    /// HISTORIQUE
    /// =========================

    $historiqueStmt = $pdo->prepare("

        SELECT

            un_produit.nom as produit,

            commande_detaillee.quantity,

            commande_detaillee.prix,

            commande.date_commande,

            commande.status

        FROM commande_detaillee

        INNER JOIN commande
        ON commande.id =
        commande_detaillee.commande_id

        INNER JOIN un_produit
        ON un_produit.id =
        commande_detaillee.produit_id

        WHERE commande.user_id = ?

        ORDER BY commande.id DESC

    ");

    $historiqueStmt->execute([$id]);

    $historique =
        $historiqueStmt->fetchAll(PDO::FETCH_ASSOC);

    /// =========================
    /// RESPONSE
    /// =========================

    echo json_encode([

        "success" => true,

        "client" => $client,

        "stats" => [

            "total_commandes" =>
                intval($totalCommandes),

            "total_depenses" =>
                intval($totalDepenses),

            "vip" => $vip
        ],

        "historique" =>
            $historique
    ]);

} catch(Exception $e) {

    echo json_encode([

        "success" => false,

        "message" =>
            $e->getMessage()
    ]);
}