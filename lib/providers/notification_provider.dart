import 'package:flutter/foundation.dart';
import '../models/index.dart';
import '../data/services/index.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  
  List<NotificationModel> _notifications = [];
  List<NotificationModel> _unreadNotifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _preferences = {};

  // Getters
  List<NotificationModel> get notifications => _notifications;
  List<NotificationModel> get unreadNotifications => _unreadNotifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get preferences => _preferences;

  // Obtenir toutes les notifications de l'utilisateur
  Future<void> getUserNotifications(String idUtilisateur) async {
    _setLoading(true);
    _clearError();

    try {
      _notifications = await _notificationService.getUserNotifications(idUtilisateur);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les notifications non lues
  Future<void> getUnreadNotifications(String idUtilisateur) async {
    _setLoading(true);
    _clearError();

    try {
      _unreadNotifications = await _notificationService.getUnreadNotifications(idUtilisateur);
      _unreadCount = _unreadNotifications.length;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir le nombre de notifications non lues
  Future<void> getUnreadCount(String idUtilisateur) async {
    try {
      _unreadCount = await _notificationService.getUnreadCount(idUtilisateur);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Marquer une notification comme lue
  Future<bool> markAsRead(String idNotification) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedNotification = await _notificationService.markAsRead(idNotification);

      // Mettre à jour dans la liste des notifications
      final index = _notifications.indexWhere((n) => n.id == idNotification);
      if (index != -1) {
        _notifications[index] = updatedNotification;
      }

      // Retirer de la liste des non lues
      _unreadNotifications.removeWhere((n) => n.id == idNotification);
      _unreadCount = _unreadNotifications.length;

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Marquer toutes les notifications comme lues
  Future<bool> markAllAsRead(String idUtilisateur) async {
    _setLoading(true);
    _clearError();

    try {
      await _notificationService.markAllAsRead(idUtilisateur);

      // Mettre à jour toutes les notifications comme lues
      _notifications = _notifications.map((n) => n.marquerCommeLu()).toList();
      _unreadNotifications.clear();
      _unreadCount = 0;

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Créer une notification (admin)
  Future<bool> createNotification({
    required String idUtilisateur,
    required String titre,
    required String message,
    required TypeNotif type,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final newNotification = await _notificationService.createNotification(
        idUtilisateur: idUtilisateur,
        titre: titre,
        message: message,
        type: type,
      );

      _notifications.insert(0, newNotification);
      
      // Si la notification n'est pas lue, l'ajouter à la liste des non lues
      if (!newNotification.estLu) {
        _unreadNotifications.insert(0, newNotification);
        _unreadCount++;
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

  // Supprimer une notification
  Future<bool> deleteNotification(String idNotification) async {
    _setLoading(true);
    _clearError();

    try {
      await _notificationService.deleteNotification(idNotification);

      _notifications.removeWhere((n) => n.id == idNotification);
      _unreadNotifications.removeWhere((n) => n.id == idNotification);
      _unreadCount = _unreadNotifications.length;

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Archiver une notification
  Future<bool> archiveNotification(String idNotification) async {
    _setLoading(true);
    _clearError();

    try {
      final archivedNotification = await _notificationService.archiveNotification(idNotification);

      // Mettre à jour dans la liste
      final index = _notifications.indexWhere((n) => n.id == idNotification);
      if (index != -1) {
        _notifications[index] = archivedNotification;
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

  // Obtenir les notifications par type
  Future<List<NotificationModel>> getNotificationsByType({
    required String idUtilisateur,
    required TypeNotif type,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      return await _notificationService.getNotificationsByType(
        idUtilisateur: idUtilisateur,
        type: type,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les notifications récentes
  Future<List<NotificationModel>> getRecentNotifications(String idUtilisateur, {int limit = 10}) async {
    _setLoading(true);
    _clearError();

    try {
      return await _notificationService.getRecentNotifications(idUtilisateur, limit: limit);
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Créer une notification de signalement automatique
  Future<bool> createSignalementNotification({
    required String idUtilisateur,
    required String description,
  }) async {
    return await createNotification(
      idUtilisateur: idUtilisateur,
      titre: 'Nouveau signalement enregistré',
      message: 'Votre signalement "$description" a été enregistré avec succès',
      type: TypeNotif.SIGNALEMENT,
    );
  }

  // Créer une notification de collecte automatique
  Future<bool> createCollecteNotification({
    required String idUtilisateur,
    required String adresse,
  }) async {
    return await createNotification(
      idUtilisateur: idUtilisateur,
      titre: 'Collecte effectuée',
      message: 'Les déchets ont été collectés à $adresse',
      type: TypeNotif.COLLECTE,
    );
  }

  // Créer une notification de rappel automatique
  Future<bool> createRappelNotification({
    required String idUtilisateur,
    required String message,
  }) async {
    return await createNotification(
      idUtilisateur: idUtilisateur,
      titre: 'Rappel important',
      message: message,
      type: TypeNotif.RAPPEL,
    );
  }

  // Obtenir les statistiques des notifications
  Future<void> getNotificationStats(String idUtilisateur) async {
    _setLoading(true);
    _clearError();

    try {
      final stats = await _notificationService.getNotificationStats(idUtilisateur);
      // Mettre à jour les statistiques si nécessaire
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Mettre à jour les préférences de notification
  Future<bool> updateNotificationPreferences({
    required String idUtilisateur,
    required bool emailNotifications,
    required bool pushNotifications,
    required bool signalementNotifications,
    required bool collecteNotifications,
    required bool rappelNotifications,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _notificationService.updateNotificationPreferences(
        idUtilisateur: idUtilisateur,
        emailNotifications: emailNotifications,
        pushNotifications: pushNotifications,
        signalementNotifications: signalementNotifications,
        collecteNotifications: collecteNotifications,
        rappelNotifications: rappelNotifications,
      );

      // Mettre à jour les préférences locales
      _preferences = {
        'emailNotifications': emailNotifications,
        'pushNotifications': pushNotifications,
        'signalementNotifications': signalementNotifications,
        'collecteNotifications': collecteNotifications,
        'rappelNotifications': rappelNotifications,
      };

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les préférences de notification
  Future<void> getNotificationPreferences(String idUtilisateur) async {
    _setLoading(true);
    _clearError();

    try {
      _preferences = await _notificationService.getNotificationPreferences(idUtilisateur);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Filtrer les notifications par type
  List<NotificationModel> filterByType(TypeNotif type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  // Filtrer les notifications non lues par type
  List<NotificationModel> filterUnreadByType(TypeNotif type) {
    return _unreadNotifications.where((n) => n.type == type).toList();
  }

  // Obtenir les notifications du jour
  List<NotificationModel> getTodayNotifications() {
    final today = DateTime.now();
    return _notifications.where((n) {
      return n.dateEnvoi.year == today.year &&
             n.dateEnvoi.month == today.month &&
             n.dateEnvoi.day == today.day;
    }).toList();
  }

  // Rafraîchir toutes les notifications
  Future<void> refreshAll(String idUtilisateur) async {
    await Future.wait([
      getUserNotifications(idUtilisateur),
      getUnreadNotifications(idUtilisateur),
      getUnreadCount(idUtilisateur),
    ]);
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

  @override
  void dispose() {
    super.dispose();
  }
}
