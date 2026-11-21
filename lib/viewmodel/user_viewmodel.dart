import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:task_manager/models/users.dart';
import 'package:task_manager/repositories/users_repository.dart';
import 'package:task_manager/services/token_storage.dart';

class UserViewModel extends ChangeNotifier {

  final UserRepository _repository;

  UserViewModel({
    UserRepository? repository,
  }) : _repository = repository ?? UserRepository();

  // ===========================================================
  // CONTROLLERS
  // ===========================================================

  final TextEditingController nomController =
      TextEditingController();

  final TextEditingController prenomController =
      TextEditingController();

  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController passwordConfirmController =
      TextEditingController();

  // ===========================================================
  // UTILISATEUR CONNECTÉ
  // ===========================================================

  User? _currentUser;

  User? get currentUser => _currentUser;

  // ===========================================================
  // AUTHENTIFICATION
  // ===========================================================

  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;

  bool _isInitializing = true;

  bool get isInitializing => _isInitializing;

  Future<void>? _restoreSessionFuture;

  // ===========================================================
  // CHARGEMENT
  // ===========================================================

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  bool _isUpdatingProfile = false;

  bool get isUpdatingProfile => _isUpdatingProfile;

  bool _isProfileLoading = false;

  bool get isProfileLoading => _isProfileLoading;

  // ===========================================================
  // PHOTO DE PROFIL
  // ===========================================================

  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedImage;

  File? get selectedImage => _selectedImage;

  bool _isUploadingPhoto = false;

  bool get isUploadingPhoto => _isUploadingPhoto;

  String? get profileImageUrl => _currentUser?.photo;

  // ===========================================================
  // ERREURS
  // ===========================================================

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  String? _profileError;

  String? get profileError => _profileError;

  // ===========================================================
  // INSCRIPTION
  // ===========================================================

  Future<bool> register() async {

    if (_isLoading) return false;

    _errorMessage = null;

    final nom = nomController.text.trim();
    final prenom = prenomController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final passwordConfirm = passwordConfirmController.text;

    if (nom.isEmpty) {
      _errorMessage = 'Le nom est obligatoire';
      notifyListeners();
      return false;
    }

    if (prenom.isEmpty) {
      _errorMessage = 'Le prénom est obligatoire';
      notifyListeners();
      return false;
    }

    if (email.isEmpty) {
      _errorMessage = 'L’adresse email est obligatoire';
      notifyListeners();
      return false;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      _errorMessage = 'Veuillez entrer une adresse email valide';
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _errorMessage =
          'Le mot de passe doit contenir au moins 6 caractères';
      notifyListeners();
      return false;
    }

    if (passwordConfirm.isEmpty) {
      _errorMessage =
          'La confirmation du mot de passe est obligatoire';
      notifyListeners();
      return false;
    }

    if (password != passwordConfirm) {
      _errorMessage =
          'Les mots de passe ne correspondent pas';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {

      final user = User(
        nom: nom,
        prenom: prenom,
        username: '${prenom.toLowerCase()}_${nom.toLowerCase()}',
        email: email,
        password: password,
      );

      await _repository.insert(user);

      return true;

    } catch (e) {

      debugPrint('ERREUR INSCRIPTION : $e');

      _errorMessage = e.toString();

      return false;

    } finally {

      _isLoading = false;
      notifyListeners();
    }
  }

  // ===========================================================
  // CONNEXION
  // ===========================================================

  Future<bool> login() async {

    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {

      final username = usernameController.text.trim();
      final password = passwordController.text;

      if (username.isEmpty || password.isEmpty) {
        _errorMessage = 'Veuillez remplir tous les champs';
        return false;
      }

      final response = await _repository.login(
        username: username,
        password: password,
      );

      final accessToken = response['access_token'];
      final refreshToken = response['refresh_token'];

      if (accessToken is! String ||
          accessToken.isEmpty ||
          refreshToken is! String ||
          refreshToken.isEmpty) {
        throw Exception('Tokens manquants ou invalides');
      }

      // Sauvegarder les tokens.

      await TokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

      // Charger le profil.

      final profileLoaded = await loadProfile();

      if (!profileLoaded) {
        throw Exception(
          'Impossible de récupérer le profil utilisateur.',
        );
      }

      _isAuthenticated = true;

      return true;

    } catch (e) {

      debugPrint('ERREUR CONNEXION : $e');

      _errorMessage = e.toString();

      await TokenStorage.clearTokens();

      _isAuthenticated = false;
      _currentUser = null;

      return false;

    } finally {

      _isLoading = false;
      notifyListeners();
    }
  }

  // ===========================================================
  // RESTAURATION DE SESSION
  // ===========================================================

  Future<void> restoreSession() async {

    // Éviter plusieurs appels simultanés.

    if (_restoreSessionFuture != null) {
      return _restoreSessionFuture!;
    }

    if (!_isInitializing) return;

    _restoreSessionFuture = _performSessionRestore();

    try {

      await _restoreSessionFuture;

    } finally {

      _restoreSessionFuture = null;
    }
  }

  Future<void> _performSessionRestore() async {

    try {

      final accessToken =
          await TokenStorage.getAccessToken();

      final refreshToken =
          await TokenStorage.getRefreshToken();

      // Vérifier la présence des tokens.

      if (accessToken == null ||
          accessToken.isEmpty ||
          refreshToken == null ||
          refreshToken.isEmpty) {

        await TokenStorage.clearTokens();

        _isAuthenticated = false;

        return;
      }

      // Vérifier la session auprès du serveur.

      final profileLoaded = await loadProfile();

      if (profileLoaded) {

        _isAuthenticated = true;

      } else {

        _isAuthenticated = false;

        await TokenStorage.clearTokens();
      }

    } catch (e) {

      debugPrint('ERREUR RESTAURATION SESSION : $e');

      _isAuthenticated = false;

    } finally {

      _isInitializing = false;

      notifyListeners();
    }
  }

  // ===========================================================
  // INITIALISER LE PROFIL
  // ===========================================================

  void initializeProfile(User user) {

    _currentUser = user;

    nomController.text = user.nom;
    prenomController.text = user.prenom;
    usernameController.text = user.username;
    emailController.text = user.email;

    _profileError = null;

    notifyListeners();
  }

  // ===========================================================
  // RÉCUPÉRER LE PROFIL
  // ===========================================================

  Future<bool> loadProfile() async {

    if (_isProfileLoading) return false;

    _isProfileLoading = true;
    _profileError = null;

    notifyListeners();

    try {

      final user = await _repository.getCurrentUser();

      initializeProfile(user);

      return true;

    } catch (e) {

      debugPrint('ERREUR CHARGEMENT PROFIL : $e');

      _profileError =
          'Impossible de récupérer votre profil.';

      return false;

    } finally {

      _isProfileLoading = false;

      notifyListeners();
    }
  }

  // ===========================================================
  // SÉLECTIONNER UNE PHOTO
  // ===========================================================

  Future<void> pickProfilePhoto() async {

    try {

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (image == null) return;

      _selectedImage = File(image.path);

      _profileError = null;

      notifyListeners();

    } catch (e) {

      debugPrint('ERREUR SÉLECTION PHOTO : $e');

      _profileError =
          'Impossible de sélectionner la photo.';

      notifyListeners();
    }
  }

  // ===========================================================
  // MODIFIER LA PHOTO
  // ===========================================================

  Future<bool> updateProfilePhoto() async {

    if (_selectedImage == null) {

      _profileError = 'Veuillez sélectionner une photo.';

      notifyListeners();

      return false;
    }

    if (_isUploadingPhoto) return false;

    if (_currentUser == null) {

      _profileError = 'Aucun utilisateur connecté.';

      notifyListeners();

      return false;
    }

    _isUploadingPhoto = true;
    _profileError = null;

    notifyListeners();

    try {

      final result = await _repository.updateProfilePhoto(
        _selectedImage!,
      );

      String? photoUrl;

      if (result is Map) {

        photoUrl = result['photo_url']?.toString() ??
            result['photo']?.toString();
      }

      _currentUser = _currentUser!.copyWith(
        photo: photoUrl ?? _currentUser!.photo,
      );

      _selectedImage = null;

      return true;

    } catch (e) {

      _profileError = e.toString();

      return false;

    } finally {

      _isUploadingPhoto = false;

      notifyListeners();
    }
  }

  // ===========================================================
  // ANNULER SÉLECTION PHOTO
  // ===========================================================

  void cancelPhotoSelection() {

    _selectedImage = null;

    _profileError = null;

    notifyListeners();
  }

  // ===========================================================
  // VALIDATION PROFIL
  // ===========================================================

  bool validateProfile() {

    _profileError = null;

    final nom = nomController.text.trim();
    final prenom = prenomController.text.trim();
    final email = emailController.text.trim();

    if (nom.isEmpty) {

      _profileError = 'Le nom est obligatoire';

    } else if (prenom.isEmpty) {

      _profileError = 'Le prénom est obligatoire';

    } else if (email.isEmpty) {

      _profileError = 'L’adresse email est obligatoire';

    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email)) {

      _profileError = 'Adresse email invalide';
    }

    notifyListeners();

    return _profileError == null;
  }

  // ===========================================================
  // MODIFIER LE PROFIL
  // ===========================================================

  Future<bool> updateProfile() async {

    if (_isUpdatingProfile) return false;

    if (_currentUser == null) {

      _profileError = 'Aucun utilisateur connecté';

      notifyListeners();

      return false;
    }

    if (!validateProfile()) return false;

    _isUpdatingProfile = true;
    _profileError = null;

    notifyListeners();

    try {

      final nom = nomController.text.trim();
      final prenom = prenomController.text.trim();
      final email = emailController.text.trim();

      await _repository.updateProfile(
        nom: nom,
        prenom: prenom,
        email: email,
      );

      final updatedUser = _currentUser!.copyWith(
        nom: nom,
        prenom: prenom,
        email: email,
      );

      initializeProfile(updatedUser);

      return true;

    } catch (e) {

      debugPrint('ERREUR MODIFICATION PROFIL : $e');

      _profileError =
          'Impossible de modifier votre profil.';

      return false;

    } finally {

      _isUpdatingProfile = false;

      notifyListeners();
    }
  }

  // ===========================================================
  // ANNULER MODIFICATION PROFIL
  // ===========================================================

  void cancelProfileUpdate() {

    if (_currentUser != null) {
      initializeProfile(_currentUser!);
    }

    _profileError = null;

    notifyListeners();
  }

  // ===========================================================
  // DÉCONNEXION
  // ===========================================================

  Future<void> logout() async {

    try {

      await TokenStorage.clearTokens();

    } catch (e) {

      debugPrint('ERREUR DÉCONNEXION : $e');

    } finally {

      _isAuthenticated = false;

      _currentUser = null;

      _selectedImage = null;

      _errorMessage = null;

      _profileError = null;

      resetForm();
    }
  }

  // ===========================================================
  // RESET FORMULAIRE
  // ===========================================================

  void resetForm() {

    nomController.clear();

    prenomController.clear();

    usernameController.clear();

    emailController.clear();

    passwordController.clear();

    passwordConfirmController.clear();

    _currentUser = null;

    _selectedImage = null;

    _errorMessage = null;

    _profileError = null;

    notifyListeners();
  }

  // ===========================================================
  // DISPOSE
  // ===========================================================

  @override
  void dispose() {

    nomController.dispose();

    prenomController.dispose();

    usernameController.dispose();

    emailController.dispose();

    passwordController.dispose();

    passwordConfirmController.dispose();

    super.dispose();
  }
}
