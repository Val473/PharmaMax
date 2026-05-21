class Reservation {
  final int id;
  final int userId;
  final int pharmacieId;
  final int produitId;
  final int quantity;
  final double price;
  final String statut;
  final String dateReservation;
  final String dateExpiration;

  Reservation({
    required this.id,
    required this.userId,
    required this.pharmacieId,
    required this.produitId,
    required this.quantity,
    required this.price,
    required this.statut,
    required this.dateReservation,
    required this.dateExpiration,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
        id: int.parse(json['id'].toString()),
        userId: int.parse(json['user_id'].toString()),
        pharmacieId: int.parse(json['pharmacie_id'].toString()),
        produitId: int.parse(json['produit_id'].toString()),
        quantity: int.parse(json['quantity'].toString()),
        price: double.parse(json['price'].toString()),
        statut: json['statut'],
        dateReservation: json['date_reservation'],
        dateExpiration: json['date_expiration'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "pharmacie_id": pharmacieId,
        "produit_id": produitId,
        "quantity": quantity,
        "price": price,
        "statut": statut,
        "date_reservation": dateReservation,
        "date_expiration": dateExpiration,
      };
}