import 'dart:math' as math;

class Localisation {
  final String id;
  final double latitude;
  final double longitude;
  final String adresse;
  final String quartier;
  final String ville;
  final String pays;

  Localisation({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.adresse,
    required this.quartier,
    this.ville = 'Brazzaville',
    this.pays = 'Congo',
  });

  // Factory constructor pour créer une localisation depuis JSON
  factory Localisation.fromJson(Map<String, dynamic> json) {
    return Localisation(
      id: json['id'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      adresse: json['adresse'] ?? '',
      quartier: json['quartier'] ?? '',
      ville: json['ville'] ?? 'Brazzaville',
      pays: json['pays'] ?? 'Congo',
    );
  }

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'adresse': adresse,
      'quartier': quartier,
      'ville': ville,
      'pays': pays,
    };
  }

  // Factory constructor depuis les coordonnées GPS
  factory Localisation.fromCoordinates({
    required String id,
    required double latitude,
    required double longitude,
    required String adresse,
    required String quartier,
  }) {
    return Localisation(
      id: id,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
      quartier: quartier,
    );
  }

  // Calculer la distance par rapport à une autre localisation (formule Haversine)
  double calculerDistance(Localisation autre) {
    const double rayonTerre = 6371; // km

    double lat1Rad = _toRadians(latitude);
    double lat2Rad = _toRadians(autre.latitude);
    double deltaLatRad = _toRadians(autre.latitude - latitude);
    double deltaLonRad = _toRadians(autre.longitude - longitude);

    double a = (deltaLatRad / 2).sin() * (deltaLatRad / 2).sin() +
        lat1Rad.cos() * lat2Rad.cos() *
        (deltaLonRad / 2).sin() * (deltaLonRad / 2).sin();

    double c = 2 * a.sqrt().asin();

    return rayonTerre * c;
  }

  // Convertir en radians
  double _toRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }

  // Formater l'adresse complète
  String formaterAdresse() {
    return '$adresse, $quartier, $ville, $pays';
  }

  // Valider si la localisation est dans Brazzaville
  bool validerZoneBrazzaville() {
    // Coordonnées approximatives de Brazzaville
    const double minLat = -4.4;
    const double maxLat = -4.2;
    const double minLon = 15.2;
    const double maxLon = 15.4;

    return latitude >= minLat && latitude <= maxLat &&
           longitude >= minLon && longitude <= maxLon;
  }

  // Copy with method
  Localisation copyWith({
    String? id,
    double? latitude,
    double? longitude,
    String? adresse,
    String? quartier,
    String? ville,
    String? pays,
  }) {
    return Localisation(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      adresse: adresse ?? this.adresse,
      quartier: quartier ?? this.quartier,
      ville: ville ?? this.ville,
      pays: pays ?? this.pays,
    );
  }

  @override
  String toString() {
    return 'Localisation(adresse: $adresse, quartier: $quartier, ville: $ville)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Localisation && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Extension sur double pour les fonctions mathématiques
extension DoubleExtension on double {
  double sin() => math.sin(this);
  double cos() => math.cos(this);
  double asin() => math.asin(this);
  double sqrt() => math.sqrt(this);
}
