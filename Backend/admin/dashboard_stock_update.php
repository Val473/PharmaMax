<?php

header("Content-Type: application/json");
require_once("../db.php");

try {

    $commande_id = $_POST["commande_id"] ?? null;
    $action = $_POST["action"] ?? null; // confirm | cancel

    if (!$commande_id || !$action) {
        echo json_encode([
            "success" => false,
            "message" => "Données manquantes"
        ]);
        exit;
    }

    $pdo->beginTransaction();

    // =========================
    // PRODUITS DE LA COMMANDE
    // =========================

    $stmt = $pdo->prepare("
        SELECT produit_id, quantity
        FROM commande_detaillee
        WHERE commande_id = ?
    ");

    $stmt->execute([$commande_id]);
    $items = $stmt->fetchAll(PDO::FETCH_ASSOC);

    foreach ($items as $item) {

        $produit_id = $item["produit_id"];
        $qty = $item["quantity"];

        // STOCK ACTUEL
        $stockStmt = $pdo->prepare("
            SELECT quantity
            FROM stock_pharmacie
            WHERE produit_id = ?
            FOR UPDATE
        ");

        $stockStmt->execute([$produit_id]);
        $stock = $stockStmt->fetch(PDO::FETCH_ASSOC);

        if (!$stock) {
            throw new Exception("Stock introuvable");
        }

        $currentStock = $stock["quantity"];

        // =========================
        // CONFIRMATION = OUT STOCK
        // =========================

        if ($action == "confirm") {

            if ($currentStock < $qty) {
                throw new Exception("Stock insuffisant pour produit ID $produit_id");
            }

            $newStock = $currentStock - $qty;

            $type = "OUT";
        }

        // =========================
        // ANNULATION = aucun changement logique
        // (ou rollback si besoin futur)
        // =========================

        else if ($action == "cancel") {

            $newStock = $currentStock;

            $type = "CANCEL";
        }

        // UPDATE STOCK
        $update = $pdo->prepare("
            UPDATE stock_pharmacie
            SET quantity = ?, updated_at = NOW()
            WHERE produit_id = ?
        ");

        $update->execute([$newStock, $produit_id]);

        // =========================
        // HISTORIQUE MOUVEMENT
        // =========================

        $log = $pdo->prepare("
            INSERT INTO stock_mouvements
            (produit_id, type, quantity, reference, created_at)
            VALUES (?, ?, ?, ?, NOW())
        ");

        $log->execute([
            $produit_id,
            $type,
            $qty,
            $commande_id
        ]);
    }

    // =========================
    // UPDATE COMMANDE STATUS
    // =========================

    $status = ($action == "confirm")
        ? "confirmee"
        : "annulee";

    $upd = $pdo->prepare("
        UPDATE commande
        SET status = ?
        WHERE id = ?
    ");

    $upd->execute([$status, $commande_id]);

    $pdo->commit();

    echo json_encode([
        "success" => true,
        "message" => "Stock mis à jour avec succès"
    ]);

} catch (Exception $e) {

    $pdo->rollBack();

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}