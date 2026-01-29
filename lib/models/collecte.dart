import 'signalement.dart';

enum StatutCollecte { PLANIFIEE, EN_COURS, TERMINEE, ANNULEE }

class Collecte {
  final String id;
  final String quartier;
  final DateTime dateCollecte;
  final String? heureCollecte;
  final StatutCollecte statut;
  final String? idAgent;

  Collecte({
    required this.id,
    required this.quartier,
    required this.dateCollecte,
    this.heureCollecte,
    this.statut = StatutCollecte.PLANIFIEE,
    this.idAgent,
  });

  // Factory constructor pour créer une collecte depuis JSON
  factory Collecte.fromJson(Map<String, dynamic> json) {
    return Collecte(
      id: json['id'] ?? '',
      quartier: (json['quartier'] ?? '').toString(),
      dateCollecte: DateTime.parse(
        (json['dateCollecte'] ?? json['date_collecte'] ?? DateTime.now().toIso8601String()).toString(),
      ),
      heureCollecte: json['heureCollecte']?.toString() ?? json['heure_collecte']?.toString(),
      statut: _parseStatutCollecte(json['statut']?.toString()),
      idAgent: json['idAgent']?.toString() ?? json['agent_id']?.toString(),
    );
  }

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quartier': quartier,
      'date_collecte': dateCollecte.toIso8601String(),
      if (heureCollecte != null) 'heure_collecte': heureCollecte,
      'statut': statut.name,
      if (idAgent != null) 'agent_id': idAgent,
    };
  }

  // Parser le statut depuis string
  static StatutCollecte _parseStatutCollecte(String? statutString) {
    switch (statutString?.toUpperCase()) {
      case 'EN_COURS':
        return StatutCollecte.EN_COURS;
      case 'TERMINEE':
        return StatutCollecte.TERMINEE;
      case 'ANNULEE':
        return StatutCollecte.ANNULEE;
      default:
        return StatutCollecte.PLANIFIEE;
    }
  }

  // Copy with method
  Collecte copyWith({
    String? id,
    String? quartier,
    DateTime? dateCollecte,
    String? heureCollecte,
    StatutCollecte? statut,
    String? idAgent,
  }) {
    return Collecte(
      id: id ?? this.id,
      quartier: quartier ?? this.quartier,
      dateCollecte: dateCollecte ?? this.dateCollecte,
      statut: statut ?? this.statut,
      heureCollecte: heureCollecte ?? this.heureCollecte,
      idAgent: idAgent ?? this.idAgent,
    );
  }

  Collecte marquerTerminee() {
    return copyWith(statut: StatutCollecte.TERMINEE);
  }

  @override
  String toString() {
    return 'Collecte(id: $id, quartier: $quartier, statut: $statut)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Collecte && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
