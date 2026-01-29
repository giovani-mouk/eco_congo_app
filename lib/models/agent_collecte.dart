import 'utilisateur.dart';

class AgentCollecte {
  final String id;
  final String idUtilisateur;
  final String matricule;
  final String zone;
  final StatutAgent statut;
  final DateTime dateDisponibilite;

  AgentCollecte({
    required this.id,
    required this.idUtilisateur,
    required this.matricule,
    required this.zone,
    this.statut = StatutAgent.DISPONIBLE,
    required this.dateDisponibilite,
  });

  // Factory constructor pour créer un agent depuis JSON
  factory AgentCollecte.fromJson(Map<String, dynamic> json) {
    return AgentCollecte(
      id: json['id'] ?? '',
      idUtilisateur: json['idUtilisateur'] ?? '',
      matricule: json['matricule'] ?? '',
      zone: json['zone'] ?? '',
      statut: _parseStatut(json['statut']),
      dateDisponibilite: DateTime.parse(json['dateDisponibilite'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idUtilisateur': idUtilisateur,
      'matricule': matricule,
      'zone': zone,
      'statut': statut.name,
      'dateDisponibilite': dateDisponibilite.toIso8601String(),
    };
  }

  // Parser le statut depuis string
  static StatutAgent _parseStatut(String? statutString) {
    switch (statutString?.toUpperCase()) {
      case 'EN_COURS':
        return StatutAgent.EN_COURS;
      case 'INDISPONIBLE':
        return StatutAgent.INDISPONIBLE;
      case 'CONGE':
        return StatutAgent.CONGE;
      default:
        return StatutAgent.DISPONIBLE;
    }
  }

  // Copy with method
  AgentCollecte copyWith({
    String? id,
    String? idUtilisateur,
    String? matricule,
    String? zone,
    StatutAgent? statut,
    DateTime? dateDisponibilite,
  }) {
    return AgentCollecte(
      id: id ?? this.id,
      idUtilisateur: idUtilisateur ?? this.idUtilisateur,
      matricule: matricule ?? this.matricule,
      zone: zone ?? this.zone,
      statut: statut ?? this.statut,
      dateDisponibilite: dateDisponibilite ?? this.dateDisponibilite,
    );
  }

  // Accepter une collecte
  AgentCollecte accepterCollecte() {
    return copyWith(
      statut: StatutAgent.EN_COURS,
      dateDisponibilite: DateTime.now(),
    );
  }

  // Mettre à jour le statut
  AgentCollecte mettreAJourStatut(StatutAgent nouveauStatut) {
    return copyWith(
      statut: nouveauStatut,
      dateDisponibilite: DateTime.now(),
    );
  }

  // Vérifier si l'agent est disponible
  bool estDisponible() {
    return statut == StatutAgent.DISPONIBLE;
  }

  // Obtenir la couleur selon le statut
  String getCouleurStatut() {
    switch (statut) {
      case StatutAgent.DISPONIBLE:
        return '#4CAF50'; // Vert
      case StatutAgent.EN_COURS:
        return '#2196F3'; // Bleu
      case StatutAgent.INDISPONIBLE:
        return '#FF9800'; // Orange
      case StatutAgent.CONGE:
        return '#9E9E9E'; // Gris
    }
  }

  @override
  String toString() {
    return 'AgentCollecte(id: $id, matricule: $matricule, zone: $zone, statut: $statut)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AgentCollecte && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum StatutAgent { DISPONIBLE, EN_COURS, INDISPONIBLE, CONGE }
