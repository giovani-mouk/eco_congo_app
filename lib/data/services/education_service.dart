import '../../models/index.dart';
import 'api_service.dart';

class EducationService {
  final ApiService _apiService = ApiService();

  // Obtenir tous les articles éducatifs
  Future<List<ContenuEducatif>> getAllArticles({TypeContenu? categorie}) async {
    try {
      String queryParams = '';
      if (categorie != null) queryParams += 'categorie=${categorie.name}';

      final response = await _apiService.get('/api/articles?$queryParams');
      
      final List<dynamic> data = response['articles'] ?? [];
      return data.map((json) => ContenuEducatif.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des articles: $e');
    }
  }

  // Obtenir un article par son ID
  Future<ContenuEducatif> getArticleById(String id) async {
    try {
      final response = await _apiService.get('/api/articles/$id');
      return ContenuEducatif.fromJson(response['article']);
    } catch (e) {
      throw Exception('Erreur lors de la récupération de l\'article: $e');
    }
  }

  // Créer un nouvel article (admin uniquement)
  Future<ContenuEducatif> createArticle({
    required String titre,
    required String description,
    required TypeContenu type,
    required String imageUrl,
    required String auteur,
    String? contenu,
    String? videoUrl,
    List<String>? tags,
  }) async {
    try {
      // Backend attendu: titre, contenu, categorie, image_url, auteur, statut
      final response = await _apiService.post('/api/articles', {
        'titre': titre,
        'contenu': contenu ?? description,
        'categorie': tags?.isNotEmpty == true ? tags!.first : type.name,
        'image_url': imageUrl,
        'auteur': auteur,
        'statut': 'PUBLIE',
      });

      return ContenuEducatif.fromJson(response['article']);
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'article: $e');
    }
  }

  // Mettre à jour un article (admin uniquement)
  Future<ContenuEducatif> updateArticle(String id, {
    String? titre,
    String? description,
    TypeContenu? type,
    String? imageUrl,
    String? auteur,
    String? contenu,
    String? videoUrl,
    List<String>? tags,
  }) async {
    try {
      final Map<String, dynamic> data = {};
      if (titre != null) data['titre'] = titre;
      if (contenu != null) data['contenu'] = contenu;
      if (description != null && contenu == null) data['contenu'] = description;
      if (type != null) data['categorie'] = type.name;
      if (tags != null && tags.isNotEmpty) data['categorie'] = tags.first;
      if (imageUrl != null) data['image_url'] = imageUrl;
      if (auteur != null) data['auteur'] = auteur;

      final response = await _apiService.put('/api/articles/$id', data);
      return ContenuEducatif.fromJson(response['article']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'article: $e');
    }
  }

  // Supprimer un article (admin uniquement)
  Future<void> deleteArticle(String id) async {
    try {
      await _apiService.delete('/api/articles/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'article: $e');
    }
  }

  // Rechercher des articles
  Future<List<ContenuEducatif>> searchArticles({
    String? query,
    TypeContenu? type,
    List<String>? tags,
  }) async {
    try {
      // Endpoint non implémenté côté backend: fallback en filtrant côté client.
      final all = await getAllArticles(categorie: type);
      if (query == null || query.trim().isEmpty) return all;
      final q = query.toLowerCase().trim();
      return all.where((a) => a.titre.toLowerCase().contains(q) || (a.contenu ?? '').toLowerCase().contains(q)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la recherche d\'articles: $e');
    }
  }

  // Obtenir les articles les plus populaires
  Future<List<ContenuEducatif>> getPopularArticles({int limit = 10}) async {
    try {
      // Non implémenté côté backend: fallback sur la liste complète.
      final all = await getAllArticles();
      return all.take(limit).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des articles populaires: $e');
    }
  }

  // Obtenir les articles récents
  Future<List<ContenuEducatif>> getRecentArticles({int limit = 10}) async {
    try {
      final all = await getAllArticles();
      return all.take(limit).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des articles récents: $e');
    }
  }

  // Marquer un article comme lu
  Future<void> markArticleAsRead(String idArticle, String idUtilisateur) async {
    try {
      // Non implémenté côté backend.
      return;
    } catch (e) {
      throw Exception('Erreur lors du marquage de l\'article comme lu: $e');
    }
  }

  // Obtenir les articles lus par un utilisateur
  Future<List<ContenuEducatif>> getReadArticles(String idUtilisateur) async {
    try {
      // Non implémenté côté backend.
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la récupération des articles lus: $e');
    }
  }

  // Partager un article
  Future<Map<String, dynamic>> shareArticle(String idArticle) async {
    try {
      // Non implémenté côté backend.
      return {
        'url': 'https://eco-congo.example/articles/$idArticle',
      };
    } catch (e) {
      throw Exception('Erreur lors du partage de l\'article: $e');
    }
  }

  // Obtenir les catégories disponibles
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      // Non implémenté côté backend: catégories dérivées de 'categorie' (ou type).
      final all = await getAllArticles();
      final set = <String>{};
      for (final a in all) {
        for (final t in a.tags) {
          if (t.trim().isNotEmpty) set.add(t.trim());
        }
      }
      return set.map((c) => {'label': c}).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des catégories: $e');
    }
  }

  // Obtenir les statistiques sur les articles
  Future<Map<String, dynamic>> getArticleStats() async {
    try {
      // Non implémenté côté backend.
      final all = await getAllArticles();
      return {
        'total': all.length,
      };
    } catch (e) {
      throw Exception('Erreur lors de la récupération des statistiques: $e');
    }
  }

  // Noter un article
  Future<void> rateArticle(String idArticle, String idUtilisateur, int note) async {
    try {
      // Non implémenté côté backend.
      return;
    } catch (e) {
      throw Exception('Erreur lors de la notation de l\'article: $e');
    }
  }

  // Obtenir la note moyenne d'un article
  Future<double> getArticleRating(String idArticle) async {
    try {
      // Non implémenté côté backend.
      return 0.0;
    } catch (e) {
      throw Exception('Erreur lors de la récupération de la note: $e');
    }
  }
}
