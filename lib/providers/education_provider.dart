import 'package:flutter/foundation.dart';
import '../models/index.dart';
import '../data/services/index.dart';

class EducationProvider extends ChangeNotifier {
  final EducationService _educationService = EducationService();
  
  List<ContenuEducatif> _articles = [];
  List<ContenuEducatif> _popularArticles = [];
  List<ContenuEducatif> _recentArticles = [];
  List<ContenuEducatif> _readArticles = [];
  ContenuEducatif? _currentArticle;
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _stats = {};

  // Getters
  List<ContenuEducatif> get articles => _articles;
  List<ContenuEducatif> get popularArticles => _popularArticles;
  List<ContenuEducatif> get recentArticles => _recentArticles;
  List<ContenuEducatif> get readArticles => _readArticles;
  ContenuEducatif? get currentArticle => _currentArticle;
  List<Map<String, dynamic>> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get stats => _stats;

  // Obtenir tous les articles
  Future<void> getAllArticles({TypeContenu? categorie}) async {
    _setLoading(true);
    _clearError();

    try {
      _articles = await _educationService.getAllArticles(categorie: categorie);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les articles populaires
  Future<void> getPopularArticles({int limit = 10}) async {
    _setLoading(true);
    _clearError();

    try {
      _popularArticles = await _educationService.getPopularArticles(limit: limit);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les articles récents
  Future<void> getRecentArticles({int limit = 10}) async {
    _setLoading(true);
    _clearError();

    try {
      _recentArticles = await _educationService.getRecentArticles(limit: limit);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir un article par son ID
  Future<void> getArticleById(String id) async {
    _setLoading(true);
    _clearError();

    try {
      _currentArticle = await _educationService.getArticleById(id);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Créer un nouvel article (admin)
  Future<bool> createArticle({
    required String titre,
    required String description,
    required TypeContenu type,
    required String imageUrl,
    required String auteur,
    String? contenu,
    String? videoUrl,
    List<String>? tags,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final newArticle = await _educationService.createArticle(
        titre: titre,
        description: description,
        type: type,
        imageUrl: imageUrl,
        auteur: auteur,
        contenu: contenu,
        videoUrl: videoUrl,
        tags: tags,
      );

      _articles.insert(0, newArticle);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Mettre à jour un article (admin)
  Future<bool> updateArticle(String id, {
    String? titre,
    String? description,
    TypeContenu? type,
    String? imageUrl,
    String? auteur,
    String? contenu,
    String? videoUrl,
    List<String>? tags,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedArticle = await _educationService.updateArticle(
        id,
        titre: titre,
        description: description,
        type: type,
        imageUrl: imageUrl,
        auteur: auteur,
        contenu: contenu,
        videoUrl: videoUrl,
        tags: tags,
      );

      // Mettre à jour dans la liste des articles
      final index = _articles.indexWhere((a) => a.id == id);
      if (index != -1) {
        _articles[index] = updatedArticle;
      }

      // Mettre à jour l'article courant
      if (_currentArticle?.id == id) {
        _currentArticle = updatedArticle;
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

  // Supprimer un article (admin)
  Future<bool> deleteArticle(String id) async {
    _setLoading(true);
    _clearError();

    try {
      await _educationService.deleteArticle(id);

      _articles.removeWhere((a) => a.id == id);
      
      if (_currentArticle?.id == id) {
        _currentArticle = null;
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

  // Rechercher des articles
  Future<List<ContenuEducatif>> searchArticles({
    String? query,
    TypeContenu? type,
    List<String>? tags,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final results = await _educationService.searchArticles(
        query: query,
        type: type,
        tags: tags,
      );
      return results;
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les articles lus par un utilisateur
  Future<void> getReadArticles(String idUtilisateur) async {
    _setLoading(true);
    _clearError();

    try {
      _readArticles = await _educationService.getReadArticles(idUtilisateur);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Marquer un article comme lu
  Future<bool> markArticleAsRead(String idArticle, String idUtilisateur) async {
    try {
      await _educationService.markArticleAsRead(idArticle, idUtilisateur);
      
      // Ajouter à la liste des articles lus
      final article = _articles.firstWhere((a) => a.id == idArticle);
      if (!_readArticles.contains(article)) {
        _readArticles.add(article);
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Obtenir les catégories
  Future<void> getCategories() async {
    _setLoading(true);
    _clearError();

    try {
      _categories = await _educationService.getCategories();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir les statistiques
  Future<void> getArticleStats() async {
    _setLoading(true);
    _clearError();

    try {
      _stats = await _educationService.getArticleStats();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Noter un article
  Future<bool> rateArticle(String idArticle, String idUtilisateur, int note) async {
    try {
      await _educationService.rateArticle(idArticle, idUtilisateur, note);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Obtenir la note moyenne d'un article
  Future<double> getArticleRating(String idArticle) async {
    try {
      return await _educationService.getArticleRating(idArticle);
    } catch (e) {
      _setError(e.toString());
      return 0.0;
    }
  }

  // Filtrer les articles par type
  List<ContenuEducatif> filterByType(TypeContenu type) {
    return _articles.where((a) => a.type == type).toList();
  }

  // Filtrer les articles par tags
  List<ContenuEducatif> filterByTags(List<String> tags) {
    return _articles.where((article) {
      return tags.any((tag) => article.tags.contains(tag));
    }).toList();
  }

  // Obtenir les articles par catégorie
  List<ContenuEducatif> getArticlesByCategory(String category) {
    return _articles.where((a) => a.tags.contains(category)).toList();
  }

  // Vérifier si un article est lu
  bool isArticleRead(String articleId) {
    return _readArticles.any((a) => a.id == articleId);
  }

  // Obtenir les suggestions de lecture
  List<ContenuEducatif> getReadingSuggestions() {
    // Logique simple : retourner les articles populaires non lus
    return _popularArticles.where((a) => !isArticleRead(a.id)).take(5).toList();
  }

  // Rafraîchir toutes les données
  Future<void> refreshAll() async {
    await Future.wait([
      getAllArticles(),
      getPopularArticles(),
      getRecentArticles(),
      getCategories(),
      getArticleStats(),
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

  // Réinitialiser l'article courant
  void clearCurrentArticle() {
    _currentArticle = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
