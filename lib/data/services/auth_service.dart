import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/index.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // Inscription
  Future<Map<String, dynamic>> register({
    required String nom,
    required String email,
    required String password,
    required String telephone,
    required String quartier,
  }) async {
    try {
      final response = await _apiService.post('/api/auth/register', {
        'nom': nom,
        'email': email,
        'password': password,
        'telephone': telephone,
        'quartier': quartier,
      });

      // Sauvegarder le token et les données utilisateur
      await _saveAuthData(response);

      return response;
    } catch (e) {
      throw Exception('Erreur lors de l\'inscription: $e');
    }
  }

  // Connexion
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post('/api/auth/login', {
        'email': email,
        'password': password,
      });

      // Sauvegarder le token et les données utilisateur
      await _saveAuthData(response);

      return response;
    } catch (e) {
      throw Exception('Erreur lors de la connexion: $e');
    }
  }

  // Obtenir les informations de l'utilisateur connecté
  Future<Utilisateur> getCurrentUser() async {
    try {
      final response = await _apiService.get('/api/auth/me');
      return Utilisateur.fromJson(response['utilisateur']);
    } catch (e) {
      throw Exception('Erreur lors de la récupération des informations utilisateur: $e');
    }
  }

  // Déconnexion
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
      _apiService.setToken('');
    } catch (e) {
      throw Exception('Erreur lors de la déconnexion: $e');
    }
  }

  // Vérifier si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Obtenir le token sauvegardé
  Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    } catch (e) {
      return null;
    }
  }

  // Obtenir les données utilisateur sauvegardées
  Future<Utilisateur?> getSavedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        final userMap = json.decode(userJson);
        return Utilisateur.fromJson(userMap);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Sauvegarder les données d'authentification
  Future<void> _saveAuthData(Map<String, dynamic> response) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Sauvegarder le token
      final token = response['token'];
      if (token != null) {
        await prefs.setString(_tokenKey, token);
        _apiService.setToken(token);
      }

      // Sauvegarder les données utilisateur
      final userData = response['utilisateur'];
      if (userData != null) {
        await prefs.setString(_userKey, json.encode(userData));
      }
    } catch (e) {
      throw Exception('Erreur lors de la sauvegarde des données d\'authentification: $e');
    }
  }

  // Initialiser le service avec le token sauvegardé
  Future<void> initialize() async {
    try {
      final token = await getToken();
      if (token != null) {
        _apiService.setToken(token);
      }
    } catch (e) {
      // Ignorer les erreurs lors de l'initialisation
    }
  }

  // Mettre à jour le profil utilisateur
  Future<Utilisateur> updateProfile({
    required String nom,
    required String telephone,
    required String quartier,
  }) async {
    try {
      final response = await _apiService.put('/api/auth/profile', {
        'nom': nom,
        'telephone': telephone,
        'quartier': quartier,
      });

      // Mettre à jour les données sauvegardées
      await _saveAuthData(response);

      return Utilisateur.fromJson(response['utilisateur'] ?? response['user']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil: $e');
    }
  }

  // Changer le mot de passe
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiService.put('/api/auth/password', {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    } catch (e) {
      throw Exception('Erreur lors du changement de mot de passe: $e');
    }
  }
}
