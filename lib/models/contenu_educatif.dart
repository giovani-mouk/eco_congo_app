enum TypeContenu { ARTICLE, VIDEO, INFOGRAPHIE, GUIDE }

class ContenuEducatif {
  final String id;
  final String titre;
  final String description;
  final TypeContenu type;
  final String imageUrl;
  final DateTime datePublication;
  final String auteur;
  final String? contenu; // Contenu détaillé pour les articles
  final String? videoUrl; // URL pour les vidéos
  final List<String> tags; // Tags pour la recherche

  ContenuEducatif({
    required this.id,
    required this.titre,
    required this.description,
    required this.type,
    required this.imageUrl,
    required this.datePublication,
    required this.auteur,
    this.contenu,
    this.videoUrl,
    this.tags = const [],
  });

  // Factory constructor pour créer un contenu éducatif depuis JSON
  factory ContenuEducatif.fromJson(Map<String, dynamic> json) {
    final contenu = (json['contenu'] ?? '').toString();
    final categorie = json['categorie']?.toString();

    return ContenuEducatif(
      id: json['id'] ?? '',
      titre: json['titre'] ?? '',
      description: (json['description'] ?? (contenu.isEmpty ? '' : (contenu.length > 120 ? '${contenu.substring(0, 120)}…' : contenu))).toString(),
      type: _parseTypeContenu(json['type']?.toString() ?? 'ARTICLE'),
      imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '').toString(),
      datePublication: DateTime.parse(
        (json['datePublication'] ?? json['date_publication'] ?? DateTime.now().toIso8601String()).toString(),
      ),
      auteur: (json['auteur'] ?? '').toString(),
      contenu: contenu.isEmpty ? null : contenu,
      videoUrl: json['videoUrl']?.toString(),
      tags: List<String>.from(json['tags'] ?? (categorie != null && categorie.isNotEmpty ? [categorie] : const [])),
    );
  }

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'type': type.name,
      'imageUrl': imageUrl,
      'datePublication': datePublication.toIso8601String(),
      'auteur': auteur,
      if (contenu != null) 'contenu': contenu,
      if (videoUrl != null) 'videoUrl': videoUrl,
      'tags': tags,
    };
  }

  // Parser le type de contenu depuis string
  static TypeContenu _parseTypeContenu(String? typeString) {
    switch (typeString?.toUpperCase()) {
      case 'VIDEO':
        return TypeContenu.VIDEO;
      case 'INFOGRAPHIE':
        return TypeContenu.INFOGRAPHIE;
      case 'GUIDE':
        return TypeContenu.GUIDE;
      default:
        return TypeContenu.ARTICLE;
    }
  }

  // Copy with method
  ContenuEducatif copyWith({
    String? id,
    String? titre,
    String? description,
    TypeContenu? type,
    String? imageUrl,
    DateTime? datePublication,
    String? auteur,
    String? contenu,
    String? videoUrl,
    List<String>? tags,
  }) {
    return ContenuEducatif(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
      datePublication: datePublication ?? this.datePublication,
      auteur: auteur ?? this.auteur,
      contenu: contenu ?? this.contenu,
      videoUrl: videoUrl ?? this.videoUrl,
      tags: tags ?? this.tags,
    );
  }

  // Obtenir l'icône selon le type
  String getIconeType() {
    switch (type) {
      case TypeContenu.ARTICLE:
        return '📄';
      case TypeContenu.VIDEO:
        return '🎥';
      case TypeContenu.INFOGRAPHIE:
        return '📊';
      case TypeContenu.GUIDE:
        return '📖';
    }
  }

  // Vérifier si le contenu est une vidéo
  bool estVideo() {
    return type == TypeContenu.VIDEO;
  }

  // Vérifier si le contenu a du texte détaillé
  bool aContenuDetaille() {
    return contenu != null && contenu!.isNotEmpty;
  }

  // Formater la date de publication
  String formaterDatePublication() {
    final now = DateTime.now();
    final difference = now.difference(datePublication);

    if (difference.inDays > 7) {
      return '${datePublication.day}/${datePublication.month}/${datePublication.year}';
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

  @override
  String toString() {
    return 'ContenuEducatif(id: $id, titre: $titre, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ContenuEducatif && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
