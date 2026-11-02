import 'package:task_manager/services/database_service.dart';
import 'package:task_manager/services/api_service.dart';
import 'package:task_manager/models/users.dart';

class UserRepository {
  final DatabaseService _databaseService;
  final ApiService _apiService;

  UserRepository({
    DatabaseService? databaseService,
    ApiService? apiService,
  })  : _databaseService = databaseService ?? DatabaseService(),
        _apiService = apiService ?? ApiService();

  // Vérifier le username dans SQLite
  Future<bool> usernameExists(String username) async {
    final db = await _databaseService.database;

    final result = await db.query(
      'users',
      columns: ['username'],
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  // Enregistrer l'utilisateur via l'API et dans SQLite
  Future<int> insert(User user) async {
  // 1. Envoyer l'utilisateur à l'API NestJS
  final response = await _apiService.registerUser(
    nom: user.nom,
    prenom: user.prenom,
    email: user.email,
    password: user.password,
    username: user.username,
  );

  // 2. Vérifier la réponse du serveur
  if (response is! Map) {
    throw Exception(
      "Réponse invalide du serveur lors de l'inscription.",
    );
  }

  // 3. Enregistrer l'utilisateur localement dans SQLite
  final db = await _databaseService.database;

  final localUser = user.toMap();

  return await db.insert('users', localUser);
}

Future<Map<String, dynamic>> login({
  required String username,
  required String password,
}) async {
  final response = await _apiService.loginUser(
    username: username,
    password: password,
  );

  if (response is! Map) {
    throw Exception('Réponse invalide du serveur.');
  }

  return Map<String, dynamic>.from(response);
}


  // Récupérer les utilisateurs depuis SQLite
  Future<List<User>> getAll() async {
    final db = await _databaseService.database;

    final result = await db.query(
      'users',
      orderBy: 'id DESC',
    );

    return result.map((map) => User.fromMap(map)).toList();
  }
}
