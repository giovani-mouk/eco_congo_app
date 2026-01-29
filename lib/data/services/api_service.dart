import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  ApiService._internal();
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  String? _token;

  // Setter pour le token d'authentification
  void setToken(String token) {
    _token = token;
  }

  // Getter pour les headers avec authentification
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Cache-Control': 'no-cache',
    'Pragma': 'no-cache',
    if (_token != null && _token!.isNotEmpty) 'Authorization': 'Bearer $_token',
  };

  // Gestion des erreurs
  void _handleError(http.Response response) {
    switch (response.statusCode) {
      case 400:
        throw Exception('Requête invalide: ${response.body}');
      case 401:
        throw Exception('Non autorisé: Veuillez vous reconnecter');
      case 403:
        throw Exception('Accès interdit');
      case 404:
        throw Exception('Ressource non trouvée');
      case 500:
        throw Exception('Erreur serveur: ${response.body}');
      default:
        throw Exception('Erreur HTTP ${response.statusCode}: ${response.body}');
    }
  }

  // Méthode GET générique
  Future<dynamic> _get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      _handleError(response);
    }
  }

  // Méthode POST générique
  Future<dynamic> _post(String endpoint, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: json.encode(data),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      _handleError(response);
    }
  }

  // Méthode PUT générique
  Future<dynamic> _put(String endpoint, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      _handleError(response);
    }
  }

  // Méthode DELETE générique
  Future<dynamic> _delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      _handleError(response);
    }
  }

  // Méthodes publiques pour les services
  Future<dynamic> get(String endpoint) => _get(endpoint);
  Future<dynamic> post(String endpoint, Map<String, dynamic> data) => _post(endpoint, data);
  Future<dynamic> put(String endpoint, Map<String, dynamic> data) => _put(endpoint, data);
  Future<dynamic> delete(String endpoint) => _delete(endpoint);
}
