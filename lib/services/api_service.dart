import 'dart:convert';
import 'dart:io';
import 'package:http_parser/http_parser.dart';



import 'package:http/http.dart' as http;
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/token_storage.dart';
import 'package:task_manager/services/database_service.dart';

class ApiService {
  static final ApiService instance = ApiService._internal();

  ApiService._internal();

  factory ApiService() => instance;

  // ===========================================================
  // CONFIGURATION
  // ===========================================================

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
        'Accept': 'application/json',
        if (authenticated && token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

      switch (method) {
        case 'GET':
          return http.get(
            uri,
            headers: headers,
          ).timeout(requestTimeout);

        case 'POST':
          return http.post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          ).timeout(requestTimeout);

        case 'PUT':
          return http.put(
            uri,
            headers: headers,
            body: jsonEncode(body),
          ).timeout(requestTimeout);

        case 'PATCH':
        return http.patch(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ).timeout(requestTimeout);

        case 'DELETE':
          return http.delete(
            uri,
            headers: headers,
          ).timeout(requestTimeout);

        default:
          throw Exception('Méthode HTTP non prise en charge : $method');
      }
    }

    try {
      // Première requête
      var response = await sendRequest();

      // =======================================================
      // GESTION DU TOKEN EXPIRÉ
      // =======================================================

      if (response.statusCode == 401 && authenticated && retry) {
        //print('Access token expiré. Tentative de renouvellement...');

        final refreshed = await refreshAccessToken();

        if (refreshed) {
          // Nouvelle requête avec le nouveau token
          return await _request(
            method,
            endpoint,
            body: body,
            authenticated: authenticated,
            retry: false,
          );
        }

        await TokenStorage.clearTokens();

        throw Exception(
          'Session expirée. Veuillez vous reconnecter.',
        );
      }

      // =======================================================
      // TRAITEMENT DES RÉPONSES
      // =======================================================

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        if (response.body.isEmpty) {
          return null;
        }

        return jsonDecode(response.body);
      }

      // Gestion des erreurs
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
      //print('ERREUR API : $e');
      rethrow;
    }
  }

  // ===========================================================
  // RENOUVELLEMENT AUTOMATIQUE DU TOKEN
  // ===========================================================

  Future<bool> refreshAccessToken() async {
    try {
      final refreshToken = await TokenStorage.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      //print('Tentative de renouvellement du token...');

      final response = await http.post(
        Uri.parse('$baseUrl/auths/refresh'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      ).timeout(requestTimeout);

      //print('REFRESH STATUS : ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is! Map || data['access_token'] is! String) {
          return false;
        }

        final newAccessToken = data['access_token'] as String;

        final newRefreshToken = data['refresh_token'] is String
            ? data['refresh_token'] as String
            : refreshToken;

        await TokenStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );

        //print('Tokens renouvelés avec succès.');

        return true;
      }

      //print('Échec du renouvellement : ${response.body}');

      return false;

    } catch (e) {
      //print('ERREUR REFRESH TOKEN : $e');
      return false;
    }
  }

  // ===========================================================
  // UTILISATEURS
  // ===========================================================

  // Récupérer l'utilisateur connecté

  Future<dynamic> getCurrentUser() async {
    return await _request(
      'GET',
      '/auths/profils',
      authenticated: true,
    );
  }

  // Inscription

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

  // Connexion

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

  // Modifier le profil

  Future<dynamic> updateUser({
    required String nom,
    required String prenom,
    required String email,
  }) async {
    return _request(
      'PUT',
      '/auths/profils',
      body: {
        'nom': nom,
        'prenom': prenom,
        'email': email,
      },
    );
  }

  // ===========================================================
  // TÂCHES
  // ===========================================================

  Future<List<Task>> getTasks() async {
  final result = await _request('GET', '/task');

  if (result is! List) {
    throw Exception('La réponse doit être une liste.');
  }

  final tasks = result.map((item) {
    return _taskFromJson(
      Map<String, dynamic>.from(item as Map),
    );
  }).toList();

  await DatabaseService.instance.saveTasks(tasks);

  return tasks;
}


  Future<Task?> getTaskById(int id) async {
    final result = await _request('GET', '/task/$id');

    if (result == null) return null;

    if (result is! Map) {
      throw Exception('Réponse invalide lors de la récupération de la tâche.');
    }

    return _taskFromJson(Map<String, dynamic>.from(result));
  }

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
      throw Exception('Le serveur n’a pas renvoyé la tâche créée.');
    }

    return _taskFromJson(Map<String, dynamic>.from(result));
  }

  Future<Task?> updateTask(Task task) async {

  if (task.id == null) {
    throw ArgumentError(
      'Impossible de modifier une tâche sans identifiant.',
    );
  }

  try {

    final result = await _request(
      'PATCH',
      '/task/${task.id}',
      body: {
        'title': task.title,
        'content': task.description,
        'priority': task.priority,
        'color': task.color,
        'dueDate': task.dueDate?.toIso8601String(),
      },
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

  } catch (e) {

    print('ERREUR MODIFICATION TÂCHE : $e');

    rethrow;
  }
}

  Future<dynamic> deleteTask(int id) async {
    return _request('DELETE', '/task/$id');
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

  // ===========================================================
// PHOTO DE PROFIL
// ===========================================================

Future<dynamic> uploadProfilePhoto(File image) async {
  try {
    print("📸 Début de l'upload de la photo");
    print("📁 Chemin : ${image.path}");
    print("📦 Taille : ${await image.length()} octets");

    final token = await TokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception("Token d'authentification introuvable");
    }

    Future<http.Response> sendPhoto(String accessToken) async {
      final uri = Uri.parse('$baseUrl/auths/profils');

      final request = http.MultipartRequest('PUT', uri);

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      });

      final multipartFile = await http.MultipartFile.fromPath(
        'photo',
        image.path,
        contentType: MediaType('image', 'png'),
      );


      request.files.add(multipartFile);

      print("🚀 URL : $uri");
      print("📤 Champ envoyé : photo");
      print("📤 Nom du fichier : ${multipartFile.filename}");
      print("📤 Type MIME : ${multipartFile.contentType}");

      final streamedResponse = await request.send()
          .timeout(requestTimeout);

      return await http.Response.fromStream(streamedResponse);
    }

    // Première tentative
    var response = await sendPhoto(token);

    print("📡 Code HTTP : ${response.statusCode}");
    print("📩 Réponse serveur : ${response.body}");

    // Renouvellement du token si nécessaire
    if (response.statusCode == 401) {
      print("🔄 Token expiré...");

      final refreshed = await refreshAccessToken();

      if (!refreshed) {
        await TokenStorage.clearTokens();
        throw Exception("Session expirée. Veuillez vous reconnecter.");
      }

      final newToken = await TokenStorage.getAccessToken();

      if (newToken == null || newToken.isEmpty) {
        throw Exception("Impossible de récupérer le nouveau token.");
      }

      print("🔁 Nouvelle tentative d'envoi...");

      response = await sendPhoto(newToken);

      print("📡 Nouveau code HTTP : ${response.statusCode}");
      print("📩 Nouvelle réponse : ${response.body}");
    }

    // Vérification du résultat
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {

      if (response.body.isEmpty) {
        print("⚠️ Réponse serveur vide");
        return null;
      }

      final result = jsonDecode(response.body);

      print("📩 Résultat décodé : $result");

      // Vérification de la photo retournée
      if (result is Map) {
        print("🖼️ Photo retournée : ${result['photo']}");

        if (result['photo'] == null) {
          print("⚠️ ATTENTION : le serveur retourne une photo NULL");
          print("⚠️ L'enregistrement de la photo n'est pas confirmé.");
        } else {
          print("✅ Photo enregistrée : ${result['photo']}");
        }
      }

      return result;
    }

    print("❌ Erreur HTTP : ${response.statusCode}");
    print("❌ Réponse : ${response.body}");

    throw Exception(
      "Erreur HTTP ${response.statusCode}: ${response.body}",
    );

  } catch (e, stackTrace) {
    print("❌ Exception upload photo : $e");
    print("📍 StackTrace : $stackTrace");
    rethrow;
  }
}

}
