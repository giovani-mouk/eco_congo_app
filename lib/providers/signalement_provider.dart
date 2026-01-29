import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/index.dart';
import '../data/services/index.dart';

class SignalementProvider extends ChangeNotifier {
  final SignalementService _signalementService = SignalementService();
  
  List<Signalement> _signalements = [];
  List<Signalement> _userSignalements = [];
  Signalement? _currentSignalement;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _stats = {};

  // Getters
  List<Signalement> get signalements => _signalements;
  List<Signalement> get userSignalements => _userSignalements;
  Signalement? get currentSignalement => _currentSignalement;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get stats => _stats;

  // Obtenir tous les signalements
  Future<void> getAllSignalements({Statut? statut, Priorite? priorite}) async {
    _setLoading(true);
    _clearError();

    try {
      _signalements = await _signalementService.getAllSignalements(
        statut: statut,
        priorite: priorite,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les signalements de l'utilisateur
  Future<void> getUserSignalements(String idUtilisateur) async {
    _setLoading(true);
    _clearError();

    try {
      _userSignalements = await _signalementService.getUserSignalements(idUtilisateur);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir un signalement par son ID
  Future<void> getSignalementById(String id) async {
    _setLoading(true);
    _clearError();

    try {
      _currentSignalement = await _signalementService.getSignalementById(id);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Créer un nouveau signalement
  Future<bool> createSignalement({
    required String idUtilisateur,
    required double latitude,
    required double longitude,
    required String description,
    required File photo,
    required Priorite priorite,
    String? adresse,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final newSignalement = await _signalementService.createSignalement(
        idUtilisateur: idUtilisateur,
        latitude: latitude,
        longitude: longitude,
        description: description,
        photo: photo,
        priorite: priorite,
        adresse: adresse,
      );

      _signalements.insert(0, newSignalement);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Mettre à jour le statut d'un signalement
  Future<bool> updateStatut(String id, Statut nouveauStatut) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedSignalement = await _signalementService.updateStatut(id, nouveauStatut);

      // Mettre à jour dans la liste des signalements
      final index = _signalements.indexWhere((s) => s.id == id);
      if (index != -1) {
        _signalements[index] = updatedSignalement;
      }

      // Mettre à jour dans la liste des signalements utilisateur
      final userIndex = _userSignalements.indexWhere((s) => s.id == id);
      if (userIndex != -1) {
        _userSignalements[userIndex] = updatedSignalement;
      }

      // Mettre à jour le signalement courant
      if (_currentSignalement?.id == id) {
        _currentSignalement = updatedSignalement;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Supprimer un signalement
  Future<bool> deleteSignalement(String id) async {
    _setLoading(true);
    _clearError();

    try {
      await _signalementService.deleteSignalement(id);

      _signalements.removeWhere((s) => s.id == id);
      _userSignalements.removeWhere((s) => s.id == id);
      
      if (_currentSignalement?.id == id) {
        _currentSignalement = null;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les signalements à proximité
  Future<List<Signalement>> getNearbySignalements({
    required double latitude,
    required double longitude,
    double radius = 5.0,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final nearbySignalements = await _signalementService.getNearbySignalements(
        latitude: latitude,
        longitude: longitude,
        radius: radius,
      );
      return nearbySignalements;
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les statistiques des signalements
  Future<void> getSignalementStats() async {
    _setLoading(true);
    _clearError();

    try {
      _stats = await _signalementService.getSignalementStats();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Rechercher des signalements
  Future<List<Signalement>> searchSignalements({
    String? query,
    Statut? statut,
    Priorite? priorite,
    String? quartier,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final results = await _signalementService.searchSignalements(
        query: query,
        statut: statut,
        priorite: priorite,
        quartier: quartier,
      );
      return results;
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Filtrer les signalements par statut
  List<Signalement> filterByStatut(Statut statut) {
    return _signalements.where((s) => s.statut == statut).toList();
  }

  // Filtrer les signalements par priorité
  List<Signalement> filterByPriorite(Priorite priorite) {
    return _signalements.where((s) => s.priorite == priorite).toList();
  }

  // Obtenir les signalements en attente
  List<Signalement> get pendingSignalements {
    return filterByStatut(Statut.EN_ATTENTE);
  }

  // Obtenir les signalements urgents
  List<Signalement> get urgentSignalements {
    return filterByPriorite(Priorite.URGENTE);
  }

  // Obtenir le nombre de signalements par statut
  Map<Statut, int> getSignalementCountByStatut() {
    final Map<Statut, int> counts = {};
    for (final statut in Statut.values) {
      counts[statut] = _signalements.where((s) => s.statut == statut).length;
    }
    return counts;
  }

  // Obtenir le nombre de signalements par priorité
  Map<Priorite, int> getSignalementCountByPriorite() {
    final Map<Priorite, int> counts = {};
    for (final priorite in Priorite.values) {
      counts[priorite] = _signalements.where((s) => s.priorite == priorite).length;
    }
    return counts;
  }

  // Rafraîchir les données
  Future<void> refresh() async {
    await getAllSignalements();
    await getSignalementStats();
  }

  // Méthodes privées pour la gestion d'état
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Réinitialiser les erreurs
  void clearError() {
    _clearError();
  }

  // Réinitialiser le signalement courant
  void clearCurrentSignalement() {
    _currentSignalement = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
