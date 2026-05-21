class Ordonnance {
  final int id;
  final int userId;
  final int pharmacieId;
  final String imageOrdonnance;
  final String statut;
  final String dateEnvoi;

  Ordonnance({
    required this.id,
    required this.userId,
    required this.pharmacieId,
    required this.imageOrdonnance,
    required this.statut,
    required this.dateEnvoi,
  });

  factory Ordonnance.fromJson(Map<String, dynamic> json) => Ordonnance(
        id: int.parse(json['id'].toString()),
        userId: int.parse(json['user_id'].toString()),
        pharmacieId: int.parse(json['pharmacie_id'].toString()),
        imageOrdonnance: json['image_ordonnance'],
        statut: json['statut'],
        dateEnvoi: json['date_envoi'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "pharmacie_id": pharmacieId,
        "image_ordonnance": imageOrdonnance,
        "statut": statut,
        "date_envoi": dateEnvoi,
      };
}