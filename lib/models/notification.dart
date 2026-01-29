enum TypeNotif { SIGNALEMENT, COLLECTE, RAPPEL, INFO }

class NotificationModel {
  final String id;
  final String idUtilisateur;
  final String titre;
  final String message;
  final DateTime dateEnvoi;
  final TypeNotif type;
  final bool estLu;

  NotificationModel({
    required this.id,
    required this.idUtilisateur,
    required this.titre,
    required this.message,
    required this.dateEnvoi,
    required this.type,
    this.estLu = false,
  });

  // Factory constructor pour créer une notification depuis JSON
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      idUtilisateur: (json['idUtilisateur'] ?? json['utilisateur_id'] ?? '').toString(),
      titre: json['titre'] ?? '',
      message: json['message'] ?? '',
      dateEnvoi: DateTime.parse(
        (json['dateEnvoi'] ?? json['date_creation'] ?? DateTime.now().toIso8601String()).toString(),
      ),
      type: _parseTypeNotif(json['type']?.toString()),
      estLu: (json['estLu'] ?? json['lue'] ?? false) == true,
    );
  }

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idUtilisateur': idUtilisateur,
      'titre': titre,
      'message': message,
      'dateEnvoi': dateEnvoi.toIso8601String(),
      'type': type.name,
      'estLu': estLu,
    };
  }

  // Parser le type de notification depuis string
  static TypeNotif _parseTypeNotif(String? typeString) {
    switch (typeString?.toUpperCase()) {
      case 'COLLECTE':
        return TypeNotif.COLLECTE;
      case 'RAPPEL':
        return TypeNotif.RAPPEL;
      case 'INFO':
        return TypeNotif.INFO;
      default:
        return TypeNotif.SIGNALEMENT;
    }
  }

  // Copy with method
  NotificationModel copyWith({
    String? id,
    String? idUtilisateur,
    String? titre,
    String? message,
    DateTime? dateEnvoi,
    TypeNotif? type,
    bool? estLu,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      idUtilisateur: idUtilisateur ?? this.idUtilisateur,
      titre: titre ?? this.titre,
      message: message ?? this.message,
      dateEnvoi: dateEnvoi ?? this.dateEnvoi,
      type: type ?? this.type,
      estLu: estLu ?? this.estLu,
    );
  }

  // Marquer comme lu
  NotificationModel marquerCommeLu() {
    return copyWith(estLu: true);
  }

  // Obtenir l'icône selon le type
  String getIconeType() {
    switch (type) {
      case TypeNotif.SIGNALEMENT:
        return '⚠️';
      case TypeNotif.COLLECTE:
        return '🚛';
      case TypeNotif.RAPPEL:
        return '⏰';
      case TypeNotif.INFO:
        return 'ℹ️';
    }
  }

  // Obtenir la couleur selon le type
  String getCouleurType() {
    switch (type) {
      case TypeNotif.SIGNALEMENT:
        return '#FF5722'; // Rouge orange
      case TypeNotif.COLLECTE:
        return '#4CAF50'; // Vert
      case TypeNotif.RAPPEL:
        return '#2196F3'; // Bleu
      case TypeNotif.INFO:
        return '#9E9E9E'; // Gris
    }
  }

  // Formater la date d'envoi
  String formaterDateEnvoi() {
    final now = DateTime.now();
    final difference = now.difference(dateEnvoi);

    if (difference.inDays > 7) {
      return '${dateEnvoi.day}/${dateEnvoi.month}/${dateEnvoi.year}';
    } else if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'À l\'instant';
    }
  }

  // Créer une notification de signalement
  factory NotificationModel.signalement({
    required String id,
    required String idUtilisateur,
    required String description,
  }) {
    return NotificationModel(
      id: id,
      idUtilisateur: idUtilisateur,
      titre: 'Nouveau signalement',
      message: 'Un nouveau dépôt de déchets a été signalé: $description',
      dateEnvoi: DateTime.now(),
      type: TypeNotif.SIGNALEMENT,
    );
  }

  // Créer une notification de collecte
  factory NotificationModel.collecte({
    required String id,
    required String idUtilisateur,
    required String adresse,
  }) {
    return NotificationModel(
      id: id,
      idUtilisateur: idUtilisateur,
      titre: 'Collecte effectuée',
      message: 'Les déchets ont été collectés à $adresse',
      dateEnvoi: DateTime.now(),
      type: TypeNotif.COLLECTE,
    );
  }

  // Créer une notification de rappel
  factory NotificationModel.rappel({
    required String id,
    required String idUtilisateur,
    required String message,
  }) {
    return NotificationModel(
      id: id,
      idUtilisateur: idUtilisateur,
      titre: 'Rappel',
      message: message,
      dateEnvoi: DateTime.now(),
      type: TypeNotif.RAPPEL,
    );
  }

  @override
  String toString() {
    return 'NotificationModel(id: $id, titre: $titre, type: $type, estLu: $estLu)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
