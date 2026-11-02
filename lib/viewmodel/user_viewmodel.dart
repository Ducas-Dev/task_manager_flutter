import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:task_manager/models/users.dart';
import 'package:task_manager/repositories/users_repository.dart';
import 'package:task_manager/services/database_service.dart';
//import 'package:task_manager/services/api_service.dart';
import 'package:task_manager/services/user_session.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepository _repository;

  UserViewModel({
    UserRepository? repository,
  }) : _repository = repository ?? UserRepository();

  // ===========================================================
  // CONTROLLERS
  // ===========================================================

  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController passwordConfirmController = TextEditingController();

  // ===========================================================
  // LOADING
  // ===========================================================

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // ===========================================================
  // ERROR
  // ===========================================================

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  // ===========================================================
  // CREATE ACCOUNT
  // ===========================================================

  Future<String> generateUniqueUsername(
  String prenom,
  String nom,
) async {
  // Normaliser le prénom et le nom
  final baseUsername = '${prenom.trim()}_${nom.trim()}'
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), '_');

  // Vérifier si le username existe déjà
  var username = baseUsername;
  var compteur = 1;

  while (await _repository.usernameExists(username)) {
    compteur++;
    username = '$baseUsername$compteur';
  }

  return username;
}


  Future<bool> register() async {
    try {
      _errorMessage = null;

      final nom = nomController.text.trim();
      final prenom = prenomController.text.trim();
      final email = emailController.text.trim();
      final password = passwordController.text;
      final passwordConfirm = passwordConfirmController.text;

      // =========================================================
      // VALIDATION NOM
      // =========================================================

      if (nom.isEmpty) {
        _errorMessage = 'Le nom est obligatoire';
        notifyListeners();
        return false;
      }

      // =========================================================
      // VALIDATION EMAIL
      // =========================================================

      if (email.isEmpty) {
        _errorMessage = 'L’adresse email est obligatoire';
        notifyListeners();
        return false;
      }

      final emailRegex = RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      );

      if (!emailRegex.hasMatch(email)) {
        _errorMessage = 'Veuillez entrer une adresse email valide';
        notifyListeners();
        return false;
      }

      // =========================================================
      // VALIDATION PASSWORD
      // =========================================================

      if (password.isEmpty) {
        _errorMessage = 'Le mot de passe est obligatoire';
        notifyListeners();
        return false;
      }

      if (password.length < 6) {
        _errorMessage =
            'Le mot de passe doit contenir au moins 6 caractères';
        notifyListeners();
        return false;
      }

      // =========================================================
      // CONFIRMATION PASSWORD
      // =========================================================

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

      // =========================================================
      // LOADING
      // =========================================================

      _isLoading = true;
      notifyListeners();

      // =========================================================
      // CREATE USER
      // =========================================================
      final username = await generateUniqueUsername(prenom, nom);

      final user = User(
        nom: nom,
        prenom: prenom,
        username: username,
        email: email,
        password: password,
      );

      await _repository.insert(user);

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();

      notifyListeners();

      return false;
    }
  }

  Future<bool> login() async {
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

    UserSession.currentUser = User.fromMap(response);

    return true;
  } catch (e) {
    debugPrint('Erreur de connexion : $e');
    _errorMessage = 'Nom d’utilisateur ou mot de passe incorrect';
    return false;
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}




  // ===========================================================
  // RESET FORM
  // ===========================================================

  void resetForm() {
    nomController.clear();
    emailController.clear();
    passwordController.clear();
    passwordConfirmController.clear();

    _errorMessage = null;

    notifyListeners();
  }

  // ===========================================================
  // DISPOSE
  // ===========================================================

  @override
  void dispose() {
    nomController.dispose();
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();

    super.dispose();
  }
}
