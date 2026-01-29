import '../../models/notification.dart';
import 'api_service.dart';

class NotificationService {
  final ApiService _apiService = ApiService();

  // Obtenir toutes les notifications d'un utilisateur
  Future<List<NotificationModel>> getUserNotifications(String idUtilisateur) async {
    try {
      // Le backend filtre par utilisateur via le token.
      final response = await _apiService.get('/api/notifications');
      
      final List<dynamic> data = response['notifications'] ?? [];
      return data.map((json) => NotificationModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des notifications: $e');
    }
  }

  // Obtenir les notifications non lues
  Future<List<NotificationModel>> getUnreadNotifications(String idUtilisateur) async {
    try {
      final all = await getUserNotifications(idUtilisateur);
      return all.where((n) => !n.estLu).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des notifications non lues: $e');
    }
  }

  // Marquer une notification comme lue
  Future<NotificationModel> markAsRead(String idNotification) async {
    try {
      final response = await _apiService.put('/api/notifications/$idNotification/read', {});
      return NotificationModel.fromJson(response['notification']);
    } catch (e) {
      throw Exception('Erreur lors du marquage de la notification comme lue: $e');
    }
  }

  // Marquer toutes les notifications comme lues
  Future<void> markAllAsRead(String idUtilisateur) async {
    try {
      // Endpoint non implémenté côté backend.
      final all = await getUserNotifications(idUtilisateur);
      for (final n in all.where((n) => !n.estLu)) {
        await markAsRead(n.id);
      }
    } catch (e) {
      throw Exception('Erreur lors du marquage de toutes les notifications comme lues: $e');
    }
  }

  // Créer une notification (admin uniquement)
  Future<NotificationModel> createNotification({
    required String idUtilisateur,
    required String titre,
    required String message,
    required TypeNotif type,
  }) async {
    try {
      final response = await _apiService.post('/api/notifications', {
        'utilisateur_id': idUtilisateur,
        'titre': titre,
        'message': message,
        'type': type.name,
      });

      return NotificationModel.fromJson(response['notification']);
    } catch (e) {
      throw Exception('Erreur lors de la création de la notification: $e');
    }
  }

  // Envoyer une notification en masse (admin uniquement)
  Future<List<NotificationModel>> sendBulkNotification({
    required List<String> idUtilisateurs,
    required String titre,
    required String message,
    required TypeNotif type,
  }) async {
    try {
      // Endpoint non implémenté côté backend.
      return [];
    } catch (e) {
      throw Exception('Erreur lors de l\'envoi de la notification en masse: $e');
    }
  }

  // Supprimer une notification
  Future<void> deleteNotification(String idNotification) async {
    try {
      // Endpoint non implémenté côté backend.
      return;
    } catch (e) {
      throw Exception('Erreur lors de la suppression de la notification: $e');
    }
  }

  // Archiver une notification
  Future<NotificationModel> archiveNotification(String idNotification) async {
    try {
      // Endpoint non implémenté côté backend.
      final all = await getUserNotifications('');
      return all.firstWhere((n) => n.id == idNotification);
    } catch (e) {
      throw Exception('Erreur lors de l\'archivage de la notification: $e');
    }
  }

  // Obtenir le nombre de notifications non lues
  Future<int> getUnreadCount(String idUtilisateur) async {
    try {
      final unread = await getUnreadNotifications(idUtilisateur);
      return unread.length;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du nombre de notifications non lues: $e');
    }
  }

  // Obtenir les notifications par type
  Future<List<NotificationModel>> getNotificationsByType({
    required String idUtilisateur,
    required TypeNotif type,
  }) async {
    try {
      final all = await getUserNotifications(idUtilisateur);
      return all.where((n) => n.type == type).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des notifications par type: $e');
    }
  }

  // Obtenir les notifications récentes
  Future<List<NotificationModel>> getRecentNotifications(String idUtilisateur, {int limit = 10}) async {
    try {
      final all = await getUserNotifications(idUtilisateur);
      return all.take(limit).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des notifications récentes: $e');
    }
  }

  // Créer une notification de signalement automatique
  Future<NotificationModel> createSignalementNotification({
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
  Future<NotificationModel> createCollecteNotification({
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
  Future<NotificationModel> createRappelNotification({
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
  Future<Map<String, dynamic>> getNotificationStats(String idUtilisateur) async {
    try {
      final all = await getUserNotifications(idUtilisateur);
      final unread = all.where((n) => !n.estLu).length;
      return {
        'total': all.length,
        'unread': unread,
      };
    } catch (e) {
      throw Exception('Erreur lors de la récupération des statistiques: $e');
    }
  }

  // Paramétrer les préférences de notification
  Future<void> updateNotificationPreferences({
    required String idUtilisateur,
    required bool emailNotifications,
    required bool pushNotifications,
    required bool signalementNotifications,
    required bool collecteNotifications,
    required bool rappelNotifications,
  }) async {
    try {
      // Non implémenté côté backend.
      return;
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour des préférences: $e');
    }
  }

  // Obtenir les préférences de notification
  Future<Map<String, dynamic>> getNotificationPreferences(String idUtilisateur) async {
    try {
      // Non implémenté côté backend.
      return {};
    } catch (e) {
      throw Exception('Erreur lors de la récupération des préférences: $e');
    }
  }
}
