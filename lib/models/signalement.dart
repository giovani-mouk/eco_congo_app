enum Statut { EN_ATTENTE, EN_COURS, COLLECTE, ANNULE }
enum Priorite { FAIBLE, MOYENNE, ELEVEE, URGENTE }

class Signalement {
  final String id;
  final String idUtilisateur;
  final double latitude;
  final double longitude;
  final String description;
  final String photoUrl;
  final DateTime dateSignalement;
  final Statut statut;
  final Priorite priorite;
  final String? adresse;

  Signalement({
    required this.id,
    required this.idUtilisateur,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.photoUrl,
    required this.dateSignalement,
    this.statut = Statut.EN_ATTENTE,
    this.priorite = Priorite.MOYENNE,
    this.adresse,
  });

  // Factory constructor pour créer un signalement depuis JSON
  factory Signalement.fromJson(Map<String, dynamic> json) {
    return Signalement(
      id: json['id'] ?? '',
      idUtilisateur: (json['idUtilisateur'] ?? json['utilisateur_id'] ?? '').toString(),
      latitude: ((json['latitude'] ?? 0.0) as num).toDouble(),
      longitude: ((json['longitude'] ?? 0.0) as num).toDouble(),
      description: json['description'] ?? '',
      photoUrl: (json['photoUrl'] ?? json['photo_url'] ?? '').toString(),
      dateSignalement: DateTime.parse(
        (json['dateSignalement'] ?? json['date_creation'] ?? DateTime.now().toIso8601String()).toString(),
      ),
      statut: _parseStatut(json['statut']),
      priorite: _parsePriorite(json['priorite']),
      adresse: json['adresse'],
    );
  }

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idUtilisateur': idUtilisateur,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'photoUrl': photoUrl,
      'dateSignalement': dateSignalement.toIso8601String(),
      'statut': statut.name,
      'priorite': priorite.name,
      if (adresse != null) 'adresse': adresse,
    };
  }

  // Parser le statut depuis string
  static Statut _parseStatut(String? statutString) {
    switch (statutString?.toUpperCase()) {
      case 'EN_COURS':
        return Statut.EN_COURS;
      case 'TRAITE':
        return Statut.COLLECTE;
      case 'COLLECTE':
        return Statut.COLLECTE;
      case 'ANNULE':
        return Statut.ANNULE;
      default:
        return Statut.EN_ATTENTE;
    }
  }

  // Parser la priorité depuis string
  static Priorite _parsePriorite(String? prioriteString) {
    switch (prioriteString?.toUpperCase()) {
      case 'FAIBLE':
        return Priorite.FAIBLE;
      case 'ELEVEE':
        return Priorite.ELEVEE;
      case 'URGENTE':
        return Priorite.URGENTE;
      default:
        return Priorite.MOYENNE;
    }
  }

  // Copy with method
  Signalement copyWith({
    String? id,
    String? idUtilisateur,
    double? latitude,
    double? longitude,
    String? description,
    String? photoUrl,
    DateTime? dateSignalement,
    Statut? statut,
    Priorite? priorite,
    String? adresse,
  }) {
    return Signalement(
      id: id ?? this.id,
      idUtilisateur: idUtilisateur ?? this.idUtilisateur,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      photoUrl: photoUrl ?? this.photoUrl,
      dateSignalement: dateSignalement ?? this.dateSignalement,
      statut: statut ?? this.statut,
      priorite: priorite ?? this.priorite,
      adresse: adresse ?? this.adresse,
    );
  }

  // Obtenir la couleur selon la priorité
  String getCouleurPriorite() {
    switch (priorite) {
      case Priorite.FAIBLE:
        return '#4CAF50'; // Vert
      case Priorite.MOYENNE:
        return '#FF9800'; // Orange
      case Priorite.ELEVEE:
        return '#FF5722'; // Rouge orange
      case Priorite.URGENTE:
        return '#F44336'; // Rouge
    }
  }

  // Obtenir la couleur selon le statut
  String getCouleurStatut() {
    switch (statut) {
      case Statut.EN_ATTENTE:
        return '#9E9E9E'; // Gris
      case Statut.EN_COURS:
        return '#2196F3'; // Bleu
      case Statut.COLLECTE:
        return '#4CAF50'; // Vert
      case Statut.ANNULE:
        return '#757575'; // Gris foncé
    }
  }

  @override
  String toString() {
    return 'Signalement(id: $id, description: $description, statut: $statut, priorite: $priorite)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Signalement && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
