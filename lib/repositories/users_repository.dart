import 'package:flutter/foundation.dart';
import 'dart:io';

import 'package:task_manager/services/api_service.dart';
import 'package:task_manager/models/users.dart';

class UserRepository {
  final ApiService _apiService;

  UserRepository({
    ApiService? apiService,
  }) : _apiService = apiService ?? ApiService();

  // ===========================================================
  // INSCRIPTION
  // ===========================================================

  Future<int> insert(User user) async {
    try {
      final response = await _apiService.registerUser(
        nom: user.nom,
        prenom: user.prenom,
        email: user.email,
        password: user.password,
        username: user.username,
      );

      if (response is! Map) {
        throw Exception('Réponse invalide du serveur.');
      }

      final data = Map<String, dynamic>.from(response);

      if (data['id'] == null) {
        throw Exception('Identifiant utilisateur absent.');
      }

      return int.parse(data['id'].toString());

    } catch (e) {
      final message = e.toString();

      if (message.contains('already exists')) {
        throw Exception('Ce nom d’utilisateur existe déjà.');
      }

      if (message.contains('400')) {
        throw Exception(
          'Informations invalides ou utilisateur existant.',
        );
      }

      rethrow;
    }
  }

  // ===========================================================
  // CONNEXION
  // ===========================================================

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _apiService.loginUser(
        username: username,
        password: password,
      );

      if (response is! Map) {
        throw Exception('Réponse invalide du serveur.');
      }

      return Map<String, dynamic>.from(response);

    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Identifiants incorrects.');
      }

      rethrow;
    }
  }

  // ===========================================================
  // RÉCUPÉRER LE PROFIL DE L'UTILISATEUR CONNECTÉ
  // ===========================================================

  Future<User> getCurrentUser() async {
    try {
      final response = await _apiService.getCurrentUser();

      debugPrint('PROFIL API : $response');

      if (response is! Map) {
        throw Exception('Réponse utilisateur invalide.');
      }

      final data = Map<String, dynamic>.from(response);

      // Accepter une réponse directe ou enveloppée dans "user".
      final userData = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'])
          : data;

      return User(
        nom: userData['nom']?.toString() ?? '',
        prenom: userData['prenom']?.toString() ?? '',
        username: userData['username']?.toString() ?? '',
        email: userData['email']?.toString() ?? '',
        password: '',
      );

    } catch (e) {
      debugPrint('ERREUR RÉCUPÉRATION PROFIL : $e');
      rethrow;
    }
  }

  // ===========================================================
  // MODIFICATION DU PROFIL
  // ===========================================================

  Future<dynamic> updateProfile({
    required String nom,
    required String prenom,
    required String email,
  }) async {
    try {
      return await _apiService.updateUser(
        nom: nom,
        prenom: prenom,
        email: email,
      );

    } catch (e) {
      debugPrint('ERREUR UPDATE PROFILE : $e');
      rethrow;
    }
  }

  // ===========================================================
// MODIFIER PHOTO DE PROFIL
// ===========================================================

  Future<dynamic> updateProfilePhoto(File image) async {
    return await ApiService.instance.uploadProfilePhoto(image);
  }

}
