class Pharmacie {
  final int id;
  final String nom;
  final String adresse;
  final String ville;
  final String telephone;
  final String email;
  final double? latitude;
  final double? longitude;
  final int proprietaireId;

  Pharmacie({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.ville,
    required this.telephone,
    required this.email,
    this.latitude,
    this.longitude,
    required this.proprietaireId,
  });

  factory Pharmacie.fromJson(Map<String, dynamic> json) => Pharmacie(
        id: int.parse(json['id'].toString()),
        nom: json['nom'],
        adresse: json['adresse'],
        ville: json['ville'],
        telephone: json['telephone'],
        email: json['email'],
        latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : null,
        longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : null,
        proprietaireId: int.parse(json['proprietaire_id'].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "nom": nom,
        "adresse": adresse,
        "ville": ville,
        "telephone": telephone,
        "email": email,
        "latitude": latitude,
        "longitude": longitude,
        "proprietaire_id": proprietaireId,
      };
}