import 'package:flutter/foundation.dart';
import '../models/index.dart';
import '../data/services/index.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  Utilisateur? _utilisateur;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Utilisateur? get utilisateur => _utilisateur;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _utilisateur != null;
  bool get isAgent => _utilisateur?.role == Role.AGENT;
  bool get isAdmin => _utilisateur?.role == Role.ADMINISTRATEUR;
  bool get isCitoyen => _utilisateur?.role == Role.CITOYEN;

  // Initialiser le provider
  Future<void> initialize() async {
    _setLoading(true);
    try {
      await _authService.initialize();
      final savedUser = await _authService.getSavedUser();
      if (savedUser != null) {
        _utilisateur = savedUser;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Inscription
  Future<bool> register({
    required String nom,
    required String email,
    required String password,
    required String telephone,
    required String quartier,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.register(
        nom: nom,
        email: email,
        password: password,
        telephone: telephone,
        quartier: quartier,
      );

      _utilisateur = Utilisateur.fromJson(response['utilisateur']);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Connexion
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );

      _utilisateur = Utilisateur.fromJson(response['utilisateur']);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Déconnexion
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _utilisateur = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Mettre à jour le profil
  Future<bool> updateProfile({
    required String nom,
    required String telephone,
    required String quartier,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedUser = await _authService.updateProfile(
        nom: nom,
        telephone: telephone,
        quartier: quartier,
      );

      _utilisateur = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Changer le mot de passe
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Rafraîchir les informations utilisateur
  Future<void> refreshUserInfo() async {
    if (_utilisateur == null) return;

    _setLoading(true);
    try {
      final currentUser = await _authService.getCurrentUser();
      _utilisateur = currentUser;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Vérifier si l'utilisateur est connecté
  Future<bool> checkAuthStatus() async {
    try {
      return await _authService.isLoggedIn();
    } catch (e) {
      return false;
    }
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

  // Obtenir le token d'authentification
  Future<String?> getToken() async {
    return await _authService.getToken();
  }

  // Mettre à jour le rôle de l'utilisateur (admin uniquement)
  void updateUserRole(Role newRole) {
    if (_utilisateur != null) {
      _utilisateur = _utilisateur!.copyWith(role: newRole);
      notifyListeners();
    }
  }

  // Désactiver/Réactiver le compte utilisateur
  void toggleUserStatus() {
    if (_utilisateur != null) {
      _utilisateur = _utilisateur!.copyWith(estActif: !_utilisateur!.estActif);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
