class Commande {
  final int id;
  final int userId;
  final int pharmacieId;
  final String status;
  final String dateCommande;

  Commande({
    required this.id,
    required this.userId,
    required this.pharmacieId,
    required this.status,
    required this.dateCommande,
  });

  factory Commande.fromJson(Map<String, dynamic> json) => Commande(
        id: int.parse(json['id'].toString()),
        userId: int.parse(json['user_id'].toString()),
        pharmacieId: int.parse(json['pharmacie_id'].toString()),
        status: json['status'],
        dateCommande: json['date_commande'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "pharmacie_id": pharmacieId,
        "status": status,
        "date_commande": dateCommande,
      };
}

class CommandeDetaillee {
  final int id;
  final int commandeId;
  final int produitId;
  final int quantity;
  final double price;

  CommandeDetaillee({
    required this.id,
    required this.commandeId,
    required this.produitId,
    required this.quantity,
    required this.price,
  });

  factory CommandeDetaillee.fromJson(Map<String, dynamic> json) => CommandeDetaillee(
        id: int.parse(json['id'].toString()),
        commandeId: int.parse(json['commande_id'].toString()),
        produitId: int.parse(json['produit_id'].toString()),
        quantity: int.parse(json['quantity'].toString()),
        price: double.parse(json['price'].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "commande_id": commandeId,
        "produit_id": produitId,
        "quantity": quantity,
        "price": price,
      };
}