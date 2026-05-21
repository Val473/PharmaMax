class Produit {
  final int id;
  final String nom;
  final String description;
  final int? categorieId;
  final String? image;

  Produit({
    required this.id,
    required this.nom,
    required this.description,
    this.categorieId,
    this.image,
  });

  factory Produit.fromJson(Map<String, dynamic> json) => Produit(
        id: int.parse(json['id'].toString()),
        nom: json['nom'],
        description: json['description'],
        categorieId: json['categorie_id'] != null ? int.parse(json['categorie_id'].toString()) : null,
        image: json['image'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "nom": nom,
        "description": description,
        "categorie_id": categorieId,
        "image": image,
      };
}