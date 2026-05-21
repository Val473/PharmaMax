class ParametresUser {
  final int id;
  final int userId;
  final bool ecranAllume;
  final bool modeDemo;
  final String? villePreferee;
  final String? assurance;
  final int nombreResultat;
  final String? typeCarte;
  final bool modeNuit;
  final String? langue;

  ParametresUser({
    required this.id,
    required this.userId,
    required this.ecranAllume,
    required this.modeDemo,
    this.villePreferee,
    this.assurance,
    required this.nombreResultat,
    this.typeCarte,
    required this.modeNuit,
    this.langue,
  });

  factory ParametresUser.fromJson(Map<String, dynamic> json) => ParametresUser(
        id: int.parse(json['id'].toString()),
        userId: int.parse(json['user_id'].toString()),
        ecranAllume: json['ecran_allume'] == 1,
        modeDemo: json['mode_demo'] == 1,
        villePreferee: json['ville_preferee'],
        assurance: json['assurance'],
        nombreResultat: int.parse(json['nombre_resultat'].toString()),
        typeCarte: json['type_carte'],
        modeNuit: json['mode_nuit'] == 1,
        langue: json['langue'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "ecran_allume": ecranAllume ? 1 : 0,
        "mode_demo": modeDemo ? 1 : 0,
        "ville_preferee": villePreferee,
        "assurance": assurance,
        "nombre_resultat": nombreResultat,
        "type_carte": typeCarte,
        "mode_nuit": modeNuit ? 1 : 0,
        "langue": langue,
      };
}