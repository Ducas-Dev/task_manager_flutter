import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/token_storage.dart';

class ApiService {
  static final ApiService instance = ApiService._internal();

  ApiService._internal();

  factory ApiService() => instance;

  // Adresse du backend
  static const String baseUrl = 'http://localhost:3000';

  static const Duration requestTimeout = Duration(seconds: 15);

  // ===========================================================
  // REQUÊTE HTTP GÉNÉRIQUE
  // ===========================================================

  Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool authenticated = true,
    bool retry = true,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    Future<http.Response> sendRequest() async {
      final token = await TokenStorage.getAccessToken();

      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (authenticated &&
            token != null &&
            token.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

      switch (method) {
        case 'GET':
          return await http.get(
            uri,
            headers: headers,
          ).timeout(requestTimeout);

        case 'POST':
          return await http.post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          ).timeout(requestTimeout);

        case 'PATCH':
          return await http.patch(
            uri,
            headers: headers,
            body: jsonEncode(body),
          ).timeout(requestTimeout);

        case 'DELETE':
          return await http.delete(
            uri,
            headers: headers,
          ).timeout(requestTimeout);

        default:
          throw Exception(
            'Méthode HTTP non prise en charge : $method',
          );
      }
    }

    try {
      print('\n========== REQUÊTE HTTP ==========');
      print('URL : $uri');
      print('MÉTHODE : $method');

      // Première requête
      var response = await sendRequest();

      print('STATUS : ${response.statusCode}');
      print('BODY : ${response.body}');

      // =======================================================
      // GESTION AUTOMATIQUE DU 401
      // =======================================================

      if (response.statusCode == 401 &&
          authenticated &&
          retry) {
        
        print('Access token expiré. Renouvellement...');

        final refreshed = await refreshAccessToken();

        if (refreshed) {
          print('Nouveau token enregistré.');

          // Relancer la requête avec le nouveau token
          response = await _request(
            method,
            endpoint,
            body: body,
            authenticated: authenticated,
            retry: false,
          );

          return response;
        } else {
          print('Renouvellement impossible.');

          await TokenStorage.clearTokens();

          throw Exception(
            'Session expirée. Veuillez vous reconnecter.',
          );
        }
      }

      // =======================================================
      // TRAITEMENT DE LA RÉPONSE
      // =======================================================

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        if (response.body.isEmpty) {
          return null;
        }

        return jsonDecode(response.body);
      }

      dynamic errorMessage = response.body;

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map) {
          errorMessage = decoded['message'] ?? decoded;
        }
      } catch (_) {}

      throw Exception(
        'Erreur HTTP ${response.statusCode} : $errorMessage',
      );

    } catch (e) {
      print('ERREUR API : $e');
      rethrow;
    }
  }

  // ===========================================================
  // RENOUVELLEMENT AUTOMATIQUE DU TOKEN
  // ===========================================================

  Future<bool> refreshAccessToken() async {
    try {
      final refreshToken =
          await TokenStorage.getRefreshToken();

      if (refreshToken == null ||
          refreshToken.isEmpty) {
        return false;
      }

      print('Tentative de renouvellement du token...');

      // Appel direct pour éviter une boucle avec _request()
      final response = await http.post(
        Uri.parse('$baseUrl/auths/refresh'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      ).timeout(requestTimeout);

      print('REFRESH STATUS : ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is! Map ||
            data['access_token'] is! String) {
          return false;
        }

        final newAccessToken =
            data['access_token'] as String;

        final newRefreshToken =
            data['refresh_token'] is String
                ? data['refresh_token'] as String
                : refreshToken;

        await TokenStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );

        print('Tokens renouvelés avec succès.');

        return true;
      }

      print('Échec du renouvellement : ${response.body}');

      return false;

    } catch (e) {
      print('ERREUR REFRESH TOKEN : $e');
      return false;
    }
  }

  // ===========================================================
  // UTILISATEURS
  // ===========================================================

  Future<dynamic> registerUser({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String username,
  }) async {
    return _request(
      'POST',
      '/auths/register',
      authenticated: false,
      body: {
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'password': password,
        'username': username,
      },
    );
  }

  Future<dynamic> loginUser({
    required String username,
    required String password,
  }) async {
    return _request(
      'POST',
      '/auths/login',
      authenticated: false,
      body: {
        'username': username,
        'password': password,
      },
    );
  }

  // ===========================================================
  // RÉCUPÉRER TOUTES LES TÂCHES
  // ===========================================================

  Future<List<Task>> getTasks() async {
    final result = await _request(
      'GET',
      '/task',
    );

    if (result is! List) {
      throw Exception(
        'La réponse de GET /task doit être une liste.',
      );
    }

    return result.map((item) {
      return _taskFromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // ===========================================================
  // RÉCUPÉRER UNE TÂCHE
  // ===========================================================

  Future<Task?> getTaskById(int id) async {
    final result = await _request(
      'GET',
      '/task/$id',
    );

    if (result == null) {
      return null;
    }

    if (result is! Map) {
      throw Exception(
        'Réponse invalide lors de la récupération de la tâche.',
      );
    }

    return _taskFromJson(
      Map<String, dynamic>.from(result),
    );
  }

  // ===========================================================
  // CRÉER UNE TÂCHE
  // ===========================================================

  Future<Task> createTask({
    required String title,
    required String description,
    String priority = 'moyenne',
    DateTime? dueDate,
  }) async {
    final result = await _request(
      'POST',
      '/task',
      body: {
        'title': title,
        'description': description,
        'priority': priority,
        'dueDate': dueDate?.toIso8601String(),
      },
    );

    if (result is! Map) {
      throw Exception(
        'Le serveur n’a pas renvoyé la tâche créée.',
      );
    }

    return _taskFromJson(
      Map<String, dynamic>.from(result),
    );
  }

  // ===========================================================
  // MODIFIER UNE TÂCHE
  // ===========================================================

  Future<Task?> updateTask(Task task) async {
    if (task.id == null) {
      throw ArgumentError(
        'Impossible de modifier une tâche sans identifiant.',
      );
    }

    final result = await _request(
      'PATCH',
      '/task/${task.id}',
      body: _taskBody(task),
    );

    if (result == null) {
      return null;
    }

    if (result is! Map) {
      throw Exception(
        'Réponse invalide lors de la modification de la tâche.',
      );
    }

    return _taskFromJson(
      Map<String, dynamic>.from(result),
    );
  }

  // ===========================================================
  // SUPPRIMER UNE TÂCHE
  // ===========================================================

  Future<dynamic> deleteTask(int id) async {
    return _request(
      'DELETE',
      '/task/$id',
    );
  }

  // ===========================================================
  // CONVERSION JSON -> TASK
  // ===========================================================

  Task _taskFromJson(Map<String, dynamic> json) {
    final normalized = <String, dynamic>{
      ...json,
      'due_date': json['due_date'] ?? json['dueDate'],
    };

    if (normalized['id'] is String) {
      normalized['id'] = int.tryParse(normalized['id']);
    }

    return Task.fromMap(normalized);
  }

  // ===========================================================
  // TASK BODY
  // ===========================================================

  Map<String, dynamic> _taskBody(Task task) {
    return {
      'title': task.title,
      'content': task.description,
      'priority': task.priority,
      'color': task.color,
      'dueDate': task.dueDate?.toIso8601String(),
    };
  }
}
