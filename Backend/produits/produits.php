<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once("../db.php");

$method = $_SERVER["REQUEST_METHOD"];

$input = json_decode(
    file_get_contents("php://input"),
    true
);

try {

    // =====================================================
    // 🔵 GET PRODUITS
    // =====================================================

    if ($method == "GET") {

        // =========================================
        // 🔍 DETAIL PRODUIT
        // =========================================

        if (isset($_GET["id"])) {

            $id = intval($_GET["id"]);

            $stmt = $pdo->prepare("
                SELECT 
                    p.*,
                    ph.nom AS pharmacie_nom
                FROM un_produit p
                LEFT JOIN pharmacies ph
                    ON p.pharmacie_id = ph.id
                WHERE p.id = ?
                LIMIT 1
            ");

            $stmt->execute([$id]);

            $produit = $stmt->fetch(PDO::FETCH_ASSOC);

            if (!$produit) {

                echo json_encode([
                    "success" => false,
                    "message" => "Produit introuvable"
                ]);

                exit();
            }

            echo json_encode([
                "success" => true,
                "produit" => $produit
            ]);

            exit();
        }

        // =========================================
        // 📂 PRODUITS PAR PHARMACIE
        // =========================================

        if (isset($_GET["pharmacie_id"])) {

            $pharmacie_id =
                intval($_GET["pharmacie_id"]);

            $stmt = $pdo->prepare("
                SELECT 
                    p.*,
                    ph.nom AS pharmacie_nom
                FROM un_produit p
                LEFT JOIN pharmacies ph
                    ON p.pharmacie_id = ph.id
                WHERE p.pharmacie_id = ?
                ORDER BY p.id DESC
            ");

            $stmt->execute([$pharmacie_id]);

            $produits =
                $stmt->fetchAll(PDO::FETCH_ASSOC);

            echo json_encode([
                "success" => true,
                "produits" => $produits
            ]);

            exit();
        }

        // =========================================
        // 📂 PRODUITS PAR CATEGORIE
        // =========================================

        if (isset($_GET["categorie_id"])) {

            $categorie_id =
                intval($_GET["categorie_id"]);

            $stmt = $pdo->prepare("
                SELECT 
                    p.*,
                    ph.nom AS pharmacie_nom
                FROM un_produit p
                LEFT JOIN pharmacies ph
                    ON p.pharmacie_id = ph.id
                WHERE p.categorie_id = ?
                ORDER BY p.id DESC
            ");

            $stmt->execute([$categorie_id]);

            $produits =
                $stmt->fetchAll(PDO::FETCH_ASSOC);

            echo json_encode([
                "success" => true,
                "produits" => $produits
            ]);

            exit();
        }

        // =========================================
        // 📦 TOUS LES PRODUITS
        // =========================================

        $stmt = $pdo->query("
            SELECT 
                p.*,
                ph.nom AS pharmacie_nom
            FROM un_produit p
            LEFT JOIN pharmacies ph
                ON p.pharmacie_id = ph.id
            ORDER BY p.id DESC
        ");

        $produits =
            $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode([
            "success" => true,
            "produits" => $produits
        ]);

        exit();
    }

    // =====================================================
    // 🟢 AJOUT PRODUIT
    // =====================================================

    elseif ($method == "POST") {

        $nom =
            $input["nom"] ?? "";

        $description =
            $input["description"] ?? "";

        $categorie_id =
            $input["categorie_id"] ?? null;

        $image =
            $input["image"] ?? "";

        $price =
            $input["price"] ?? 0;

        $stock =
            $input["stock"] ?? 0;

        $pharmacie_id =
            $input["pharmacie_id"] ?? null;

        // =========================
        // VALIDATION
        // =========================

        if (
            empty($nom) ||
            empty($categorie_id) ||
            empty($pharmacie_id)
        ) {

            echo json_encode([
                "success" => false,
                "message" =>
                    "Nom, catégorie et pharmacie requis"
            ]);

            exit();
        }

        // =========================
        // INSERT
        // =========================

        $stmt = $pdo->prepare("
            INSERT INTO un_produit (
                nom,
                description,
                categorie_id,
                image,
                price,
                stock,
                pharmacie_id
            )
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ");

        $stmt->execute([
            $nom,
            $description,
            $categorie_id,
            $image,
            $price,
            $stock,
            $pharmacie_id
        ]);

        echo json_encode([
            "success" => true,
            "message" => "Produit ajouté avec succès"
        ]);

        exit();
    }

    // =====================================================
    // 🟡 MODIFIER PRODUIT
    // =====================================================

    elseif (
        $method == "PUT" &&
        isset($_GET["id"])
    ) {

        $id = intval($_GET["id"]);

        $stmt = $pdo->prepare("
            SELECT *
            FROM un_produit
            WHERE id = ?
        ");

        $stmt->execute([$id]);

        if (!$stmt->fetch()) {

            echo json_encode([
                "success" => false,
                "message" => "Produit introuvable"
            ]);

            exit();
        }

        $fields = [];
        $values = [];

        foreach (
            [
                "nom",
                "description",
                "categorie_id",
                "image",
                "price",
                "stock"
            ] as $field
        ) {

            if (isset($input[$field])) {

                $fields[] =
                    "$field = ?";

                $values[] =
                    $input[$field];
            }
        }

        if (empty($fields)) {

            echo json_encode([
                "success" => false,
                "message" =>
                    "Aucune donnée à modifier"
            ]);

            exit();
        }

        $values[] = $id;

        $sql = "
            UPDATE un_produit
            SET " . implode(",", $fields) . "
            WHERE id = ?
        ";

        $stmt = $pdo->prepare($sql);

        $stmt->execute($values);

        echo json_encode([
            "success" => true,
            "message" => "Produit modifié"
        ]);

        exit();
    }

    // =====================================================
    // 🔴 DELETE PRODUIT
    // =====================================================

    elseif (
        $method == "DELETE" &&
        isset($_GET["id"])
    ) {

        $id = intval($_GET["id"]);

        $stmt = $pdo->prepare("
            DELETE FROM un_produit
            WHERE id = ?
        ");

        $stmt->execute([$id]);

        echo json_encode([
            "success" => true,
            "message" => "Produit supprimé"
        ]);

        exit();
    }

    // =====================================================
    // ❌ ERREUR
    // =====================================================

    echo json_encode([
        "success" => false,
        "message" => "Action invalide"
    ]);

} catch (Exception $e) {

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}