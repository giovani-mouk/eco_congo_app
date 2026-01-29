import 'dart:io';

import '../../models/index.dart';
import 'api_service.dart';

class SignalementService {
  final ApiService _apiService = ApiService();

  // Créer un nouveau signalement
  Future<Signalement> createSignalement({
    required String idUtilisateur,
    required double latitude,
    required double longitude,
    required String description,
    required File photo,
    required Priorite priorite,
    String? adresse,
  }) async {
    try {
      // L'API backend attend: description, photo_url, latitude, longitude, priorite
      // L'utilisateur est déduit du Bearer token (idUtilisateur n'est pas utilisé côté serveur)
      final response = await _apiService.post('/api/signalements', {
        'description': description,
        'photo_url': photo.path,
        'latitude': latitude,
        'longitude': longitude,
        'priorite': priorite.name,
      });

      return Signalement.fromJson(response['signalement']);
    } catch (e) {
      throw Exception('Erreur lors de la création du signalement: $e');
    }
  }

  // Obtenir tous les signalements
  Future<List<Signalement>> getAllSignalements({
    Statut? statut,
    Priorite? priorite,
  }) async {
    try {
      String queryParams = '';
      if (statut != null) queryParams += 'statut=${statut.name}&';
      if (priorite != null) queryParams += 'priorite=${priorite.name}&';

      final response = await _apiService.get('/api/signalements?$queryParams');
      
      final List<dynamic> data = response['signalements'] ?? [];
      return data.map((json) => Signalement.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des signalements: $e');
    }
  }

  // Obtenir les signalements d'un utilisateur
  Future<List<Signalement>> getUserSignalements(String idUtilisateur) async {
    try {
      // Le backend filtre déjà par utilisateur si le rôle est CITOYEN.
      final response = await _apiService.get('/api/signalements');
      
      final List<dynamic> data = response['signalements'] ?? [];
      return data.map((json) => Signalement.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des signalements utilisateur: $e');
    }
  }

  // Obtenir un signalement par son ID
  Future<Signalement> getSignalementById(String id) async {
    try {
      final response = await _apiService.get('/api/signalements/$id');
      return Signalement.fromJson(response['signalement']);
    } catch (e) {
      throw Exception('Erreur lors de la récupération du signalement: $e');
    }
  }

  // Mettre à jour le statut d'un signalement
  Future<Signalement> updateStatut(String id, Statut nouveauStatut) async {
    try {
      // Le backend utilise TRAITE comme statut final. Dans l'app, on utilise COLLECTE.
      final statutApi = nouveauStatut == Statut.COLLECTE ? 'TRAITE' : nouveauStatut.name;

      final response = await _apiService.put('/api/signalements/$id/status', {
        'statut': statutApi,
      });

      return Signalement.fromJson(response['signalement']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du statut: $e');
    }
  }

  // Supprimer un signalement
  Future<void> deleteSignalement(String id) async {
    try {
      await _apiService.delete('/api/signalements/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression du signalement: $e');
    }
  }

  // Obtenir les signalements à proximité
  Future<List<Signalement>> getNearbySignalements({
    required double latitude,
    required double longitude,
    double radius = 5.0, // rayon en km
  }) async {
    try {
      // Endpoint optionnel; fallback: renvoyer les 200 derniers.
      final response = await _apiService.get('/api/signalements');
      final List<dynamic> data = response['signalements'] ?? [];
      return data.map((json) => Signalement.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des signalements à proximité: $e');
    }
  }

  // Obtenir les statistiques des signalements
  Future<Map<String, dynamic>> getSignalementStats() async {
    try {
      final response = await _apiService.get('/api/signalements/stats');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors de la récupération des statistiques: $e');
    }
  }

  // Rechercher des signalements
  Future<List<Signalement>> searchSignalements({
    String? query,
    Statut? statut,
    Priorite? priorite,
    String? quartier,
  }) async {
    try {
      // Endpoint optionnel; fallback: filtrer côté client.
      final all = await getAllSignalements(statut: statut, priorite: priorite);
      if (query == null || query.trim().isEmpty) return all;

      final q = query.toLowerCase().trim();
      return all.where((s) => s.description.toLowerCase().contains(q)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la recherche des signalements: $e');
    }
  }
}
