import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:task_manager/models/task.dart';

class ApiService {
  static final ApiService instance = ApiService._internal();

  ApiService._internal();

  factory ApiService() => instance;

  static const String baseUrl = 'http://localhost:3000';

  static const Duration requestTimeout = Duration(seconds: 10);

  // ===========================================================
  // REQUÊTE HTTP GÉNÉRIQUE
  // ===========================================================

  Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await http.get(
                uri,
                headers: {'Content-Type': 'application/json'},
              )
              .timeout(requestTimeout);
          break;

        case 'POST':
          response = await http
              .post(
                uri,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode(body),
              )
              .timeout(requestTimeout);
          break;

        case 'PATCH':
          response = await http
              .patch(
                uri,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode(body),
              )
              .timeout(requestTimeout);
          break;

        case 'DELETE':
          response = await http
              .delete(
                uri,
                headers: {'Content-Type': 'application/json'},
              )
              .timeout(requestTimeout);
          break;

        default:
          throw Exception(
            'Méthode HTTP non prise en charge : $method',
          );
      }
    } catch (e) {
      throw Exception('Impossible de contacter le serveur : $e');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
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
  }

  // ===========================================================
  // CONVERSION JSON -> TASK
  // ===========================================================

  Task _taskFromJson(Map<String, dynamic> json) {
    // Le serveur peut utiliser dueDate ou due_date.
    final normalized = <String, dynamic>{
      ...json,
      'due_date': json['due_date'] ?? json['dueDate'],
    };

    // Certains serveurs renvoient les identifiants sous forme de String.
    if (normalized['id'] is String) {
      normalized['id'] = int.tryParse(normalized['id']);
    }

    return Task.fromMap(normalized);
  }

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
    final result = await _request('GET', '/task');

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
    final result = await _request('GET', '/task/$id');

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
    return _request('DELETE', '/task/$id');
  }
}
