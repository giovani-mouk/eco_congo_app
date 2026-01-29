import '../../models/index.dart';
import 'api_service.dart';

class CollecteService {
  final ApiService _apiService = ApiService();

  // Planifier une nouvelle collecte
  Future<Collecte> planifierCollecte({
    required String idSignalement,
    required String idAgent,
    required DateTime dateCollecte,
    String? commentaire,
  }) async {
    try {
      // Le backend actuel ne gère pas idSignalement/commentaire.
      // On conserve la signature côté app, mais on envoie un payload compatible.
      final response = await _apiService.post('/api/collectes', {
        'quartier': 'Poto-Poto',
        'date_collecte': dateCollecte.toIso8601String(),
        'agent_id': idAgent,
      });

      return Collecte.fromJson(response['collecte']);
    } catch (e) {
      throw Exception('Erreur lors de la planification de la collecte: $e');
    }
  }

  // Obtenir toutes les collectes
  Future<List<Collecte>> getAllCollectes({
    String? quartier,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      String queryParams = '';
      if (quartier != null && quartier.isNotEmpty) queryParams += 'quartier=$quartier&';
      if (fromDate != null) queryParams += 'from=${fromDate.toIso8601String()}&';
      if (toDate != null) queryParams += 'to=${toDate.toIso8601String()}&';

      final response = await _apiService.get('/api/collectes?$queryParams');
      
      final List<dynamic> data = response['collectes'] ?? [];
      return data.map((json) => Collecte.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des collectes: $e');
    }
  }

  // Obtenir les collectes d'un agent
  Future<List<Collecte>> getAgentCollectes(String idAgent) async {
    try {
      // Endpoint non implémenté côté backend: fallback sur la liste complète.
      final all = await getAllCollectes();
      return all.where((c) => c.idAgent == idAgent).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des collectes de l\'agent: $e');
    }
  }

  // Obtenir une collecte par son ID
  Future<Collecte> getCollecteById(String id) async {
    try {
      // Endpoint non implémenté côté backend: fallback en filtrant la liste.
      final all = await getAllCollectes();
      return all.firstWhere((c) => c.id == id);
    } catch (e) {
      throw Exception('Erreur lors de la récupération de la collecte: $e');
    }
  }

  // Mettre à jour une collecte
  Future<Collecte> updateCollecte(String id, {
    DateTime? dateCollecte,
    Statut? statut,
    String? commentaire,
  }) async {
    try {
      final Map<String, dynamic> data = {};
      if (dateCollecte != null) data['date_collecte'] = dateCollecte.toIso8601String();
      if (statut != null) {
        data['statut'] = statut == Statut.COLLECTE ? 'TERMINEE' : statut.name;
      }

      final response = await _apiService.put('/api/collectes/$id', data);
      return Collecte.fromJson(response['collecte']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de la collecte: $e');
    }
  }

  // Marquer une collecte comme terminée
  Future<Collecte> marquerCollecteTerminee(String id, {String? commentaire}) async {
    try {
      // Endpoint non implémenté côté backend: utiliser update.
      return await updateCollecte(id, statut: Statut.COLLECTE);
    } catch (e) {
      throw Exception('Erreur lors de la finalisation de la collecte: $e');
    }
  }

  // Annuler une collecte
  Future<Collecte> annulerCollecte(String id, {String? motif}) async {
    try {
      // Endpoint non implémenté côté backend: utiliser update.
      return await updateCollecte(id, statut: Statut.ANNULE);
    } catch (e) {
      throw Exception('Erreur lors de l\'annulation de la collecte: $e');
    }
  }

  // Obtenir le calendrier des collectes par quartier
  Future<Map<String, dynamic>> getCalendrierCollectes({
    required String quartier,
    required int mois,
    required int annee,
  }) async {
    try {
      // Endpoint non implémenté côté backend: construire un calendrier simple depuis /api/collectes.
      final from = DateTime(annee, mois, 1);
      final to = DateTime(annee, mois + 1, 0);
      final collectes = await getAllCollectes(quartier: quartier, fromDate: from, toDate: to);

      return {
        'quartier': quartier,
        'mois': mois,
        'annee': annee,
        'collectes': collectes.map((c) => c.toJson()).toList(),
      };
    } catch (e) {
      throw Exception('Erreur lors de la récupération du calendrier: $e');
    }
  }

  // Obtenir les statistiques des collectes
  Future<Map<String, dynamic>> getCollecteStats() async {
    try {
      // Endpoint non implémenté côté backend.
      final all = await getAllCollectes();
      return {
        'total': all.length,
        'terminees': all.where((c) => c.statut == StatutCollecte.TERMINEE).length,
        'planifiees': all.where((c) => c.statut == StatutCollecte.PLANIFIEE).length,
      };
    } catch (e) {
      throw Exception('Erreur lors de la récupération des statistiques: $e');
    }
  }

  // Optimiser les tournées de collecte
  Future<List<Map<String, dynamic>>> optimiserTournees({
    required String quartier,
    required List<String> idSignalements,
  }) async {
    try {
      // Non implémenté côté backend.
      return [];
    } catch (e) {
      throw Exception('Erreur lors de l\'optimisation des tournées: $e');
    }
  }

  // Obtenir les collectes en cours pour un agent
  Future<List<Collecte>> getCollectesEnCours(String idAgent) async {
    try {
      final all = await getAllCollectes();
      return all.where((c) => c.idAgent == idAgent && c.statut == StatutCollecte.EN_COURS).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des collectes en cours: $e');
    }
  }

  // Générer un rapport de collecte
  Future<Map<String, dynamic>> genererRapportCollecte({
    String? idAgent,
    DateTime? fromDate,
    DateTime? toDate,
    String? quartier,
  }) async {
    try {
      final all = await getAllCollectes(quartier: quartier, fromDate: fromDate, toDate: toDate);
      final filtered = idAgent == null ? all : all.where((c) => c.idAgent == idAgent).toList();

      return {
        'total': filtered.length,
        'collectes': filtered.map((c) => c.toJson()).toList(),
      };
    } catch (e) {
      throw Exception('Erreur lors de la génération du rapport: $e');
    }
  }
}
