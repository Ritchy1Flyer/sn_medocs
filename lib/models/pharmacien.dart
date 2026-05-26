class Pharmacien {
  Pharmacien({
    required this.id,
    required this.nom,
    required this.email,
    required this.idPharmacie,
  });

  final String id;
  final String nom;
  final String email;
  final String idPharmacie;

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'email': email,
      'idPharmacie': idPharmacie,
    };
  }

  factory Pharmacien.fromMap(String id, Map<String, dynamic> map) {
    return Pharmacien(
      id: id,
      nom: map['nom'] as String? ?? '',
      email: map['email'] as String? ?? '',
      idPharmacie: map['idPharmacie'] as String? ?? '',
    );
  }
}
