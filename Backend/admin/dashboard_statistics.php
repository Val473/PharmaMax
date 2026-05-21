<?php

header("Content-Type: application/json");

require_once("../db.php");

try {

    /// =========================
    /// TOTAL VENTES
    /// =========================

    $salesStmt = $pdo->query("
        SELECT COALESCE(
            SUM(quantity * prix), 0
        ) as total_sales
        FROM commande_detaillee
    ");

    $totalSales =
        $salesStmt->fetch(PDO::FETCH_ASSOC);

    /// =========================
    /// TOTAL COMMANDES
    /// =========================

    $ordersStmt = $pdo->query("
        SELECT COUNT(*) as total_orders
        FROM commande
    ");

    $totalOrders =
        $ordersStmt->fetch(PDO::FETCH_ASSOC);

    /// =========================
    /// TOTAL CLIENTS
    /// =========================

    $clientsStmt = $pdo->query("
        SELECT COUNT(*) as total_clients
        FROM users
        WHERE role = 'client'
    ");

    $totalClients =
        $clientsStmt->fetch(PDO::FETCH_ASSOC);

    /// =========================
    /// TOTAL PRODUITS
    /// =========================

    $productsStmt = $pdo->query("
        SELECT COUNT(*) as total_products
        FROM un_produit
    ");

    $totalProducts =
        $productsStmt->fetch(PDO::FETCH_ASSOC);

    /// =========================
    /// TOP PRODUITS
    /// =========================

    $topStmt = $pdo->query("

        SELECT
            un_produit.nom,
            SUM(
                commande_detaillee.quantity
            ) as ventes

        FROM commande_detaillee

        INNER JOIN un_produit
        ON un_produit.id =
        commande_detaillee.produit_id

        GROUP BY produit_id

        ORDER BY ventes DESC

        LIMIT 5
    ");

    $topProducts =
        $topStmt->fetchAll(PDO::FETCH_ASSOC);

    /// =========================
    /// COMMANDES AUJOURD'HUI
    /// =========================

    $todayStmt = $pdo->query("
        SELECT COUNT(*) as total
        FROM commande
        WHERE DATE(date_commande) = CURDATE()
    ");

    $todayOrders =
        $todayStmt->fetch(PDO::FETCH_ASSOC);

    /// =========================
    /// COMMANDES SEMAINE
    /// =========================

    $weekStmt = $pdo->query("
        SELECT COUNT(*) as total
        FROM commande
        WHERE YEARWEEK(date_commande, 1)
        = YEARWEEK(CURDATE(), 1)
    ");

    $weekOrders =
        $weekStmt->fetch(PDO::FETCH_ASSOC);

    /// =========================
    /// COMMANDES MOIS
    /// =========================

    $monthStmt = $pdo->query("
        SELECT COUNT(*) as total
        FROM commande
        WHERE MONTH(date_commande)
        = MONTH(CURDATE())
    ");

    $monthOrders =
        $monthStmt->fetch(PDO::FETCH_ASSOC);


    /// =========================
    /// COMMANDES RETIRÉES
    /// =========================

    $deliveredStmt = $pdo->query("

    SELECT COUNT(*) as total

    FROM commande

    WHERE status = 'Retirée'
");

    $delivered =
        $deliveredStmt->fetchColumn();

    /// =========================
    /// TOTAL COMMANDES
    /// =========================

    $totalOrdersCount = $pdo->query("
    SELECT COUNT(*) FROM commande
")->fetchColumn();

    /// =========================
    /// RESERVATIONS CONFIRMÉES
    /// =========================

    $reservationStmt = $pdo->query("

    SELECT COUNT(*) as total

    FROM reservation

    WHERE statut = 'Confirmé'
");

    $reservations =
        $reservationStmt->fetchColumn();

    /// =========================
    /// TOTAL RESERVATIONS
    /// =========================

    $totalReservations = $pdo->query("
    SELECT COUNT(*) FROM reservation
")->fetchColumn();

    /// =========================
    /// CLIENTS FIDELES
    /// =========================

    $fidelesStmt = $pdo->query("

    SELECT COUNT(*) FROM (

        SELECT user_id

        FROM commande

        GROUP BY user_id

        HAVING COUNT(id) >= 3

    ) as fideles
");

    $fideles =
        $fidelesStmt->fetchColumn();

    /// =========================
    /// TOTAL CLIENTS
    /// =========================

    $totalClientsCount = $pdo->query("

    SELECT COUNT(*)

    FROM users

    WHERE role = 'client'
")->fetchColumn();

    /// =========================
    /// POURCENTAGES
    /// =========================

    $livreesPercent =
        $totalOrdersCount > 0
        ? round(
            $delivered /
                $totalOrdersCount,
            2
        )
        : 0;

    $reservationPercent =
        $totalReservations > 0
        ? round(
            $reservations /
                $totalReservations,
            2
        )
        : 0;

    $fidelesPercent =
        $totalClientsCount > 0
        ? round(
            $fideles /
                $totalClientsCount,
            2
        )
        : 0;



/// =========================
/// EVOLUTION DES VENTES
/// =========================

$evolutionStmt = $pdo->query("
    SELECT
        DATE(date_commande) as jour,
        SUM(total) as ventes
    FROM commande
    WHERE status = 'Confimée'
    GROUP BY DATE(date_commande)
    ORDER BY DATE(date_commande) ASC
    LIMIT 7
");

$evolution = $evolutionStmt->fetchAll(PDO::FETCH_ASSOC);


    /// =========================
    /// RESPONSE
    /// =========================

    echo json_encode([

        "success" => true,

        "stats" => [

            "sales" =>
            intval(
                $totalSales["total_sales"]
            ),

            "orders" =>
            intval(
                $totalOrders["total_orders"]
            ),

            "clients" =>
            intval(
                $totalClients["total_clients"]
            ),

            "products" =>
            intval(
                $totalProducts["total_products"]
            ),
        ],

        "resume" => [

            "today" =>
            intval(
                $todayOrders["total"]
            ),

            "week" =>
            intval(
                $weekOrders["total"]
            ),

            "month" =>
            intval(
                $monthOrders["total"]
            ),
        ],
         

        "top_products" =>
        $topProducts,


        "evolution" => $evolution,

        "repartition" => [

            "livrees" =>
            $livreesPercent,

            "reservations" =>
            $reservationPercent,

            "fideles" =>
            $fidelesPercent
        ],



        
    ]);
} catch (Exception $e) {

    echo json_encode([

        "success" => false,

        "message" =>
        $e->getMessage()
    ]);
}
