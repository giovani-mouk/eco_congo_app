enum Role { CITOYEN, AGENT, ADMINISTRATEUR }

class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String telephone;
  final Role role;
  final String quartier;
  final DateTime dateInscription;
  final bool estActif;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.role,
    required this.quartier,
    required this.dateInscription,
    this.estActif = true,
  });

  // Factory constructor pour créer un utilisateur depuis JSON
  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'] ?? '',
      nom: json['nom'] ?? '',
      email: json['email'] ?? '',
      telephone: (json['telephone'] ?? '').toString(),
      role: _parseRole(json['role']),
      quartier: (json['quartier'] ?? '').toString(),
      dateInscription: DateTime.parse(
        (json['dateInscription'] ?? json['date_creation'] ?? DateTime.now().toIso8601String()).toString(),
      ),
      estActif: (json['estActif'] ?? true) == true,
    );
  }

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'email': email,
      'telephone': telephone,
      'role': role.name,
      'quartier': quartier,
      'dateInscription': dateInscription.toIso8601String(),
      'estActif': estActif,
    };
  }

  // Parser le rôle depuis string
  static Role _parseRole(String? roleString) {
    switch (roleString?.toUpperCase()) {
      case 'AGENT':
        return Role.AGENT;
      case 'ADMINISTRATEUR':
        return Role.ADMINISTRATEUR;
      default:
        return Role.CITOYEN;
    }
  }

  // Copy with method
  Utilisateur copyWith({
    String? id,
    String? nom,
    String? email,
    String? telephone,
    Role? role,
    String? quartier,
    DateTime? dateInscription,
    bool? estActif,
  }) {
    return Utilisateur(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      role: role ?? this.role,
      quartier: quartier ?? this.quartier,
      dateInscription: dateInscription ?? this.dateInscription,
      estActif: estActif ?? this.estActif,
    );
  }

  @override
  String toString() {
    return 'Utilisateur(id: $id, nom: $nom, email: $email, role: $role, quartier: $quartier)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Utilisateur && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
