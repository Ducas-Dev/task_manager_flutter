import 'package:sqflite/sqflite.dart';

import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/database_service.dart';
import 'package:task_manager/services/api_service.dart';

class TaskRepository {
  final DatabaseService _databaseService;
  final ApiService _apiService;

  TaskRepository({
    DatabaseService? databaseService,
    ApiService? apiService,
  })  : _databaseService = databaseService ?? DatabaseService(),
        _apiService = apiService ?? ApiService();

  // ===========================================================
  // CREATE
  // ===========================================================

  Future<int> insert(Task task) async {
    try {
      final createdTask = await _apiService.createTask(
        title: task.title,
        description: task.description,
        priority: task.priority,
        dueDate: task.dueDate,
      );

      return await _saveLocally(createdTask);
    } catch (e) {
      print('Création via API impossible : $e');
      print('Tentative de création locale.');

      return _saveLocally(task);
    }
  }

  Future<int> _saveLocally(Task task) async {
    final db = await _databaseService.database;

    final map = task.toMap();

    // SQLite génère son propre identifiant local.
    map.remove('id');

    return db.insert('tasks', map);
  }

  // ===========================================================
  // READ ALL
  // ===========================================================

  Future<List<Task>> getAll() async {
    try {
      final tasks = await _apiService.getTasks();

      await _cacheTasks(tasks);

      return tasks;
    } catch (e) {
      print('API indisponible : lecture locale. Erreur : $e');

      final db = await _databaseService.database;

      final result = await db.query(
        'tasks',
        orderBy: 'id DESC',
      );

      return result.map((map) {
        return Task.fromMap(
          Map<String, dynamic>.from(map),
        );
      }).toList();
    }
  }

  Future<void> _cacheTasks(List<Task> tasks) async {
    final db = await _databaseService.database;

    await db.transaction((txn) async {
      for (final task in tasks) {
        await txn.insert(
          'tasks',
          task.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // ===========================================================
  // READ ONE
  // ===========================================================

  Future<Task?> getById(int id) async {
    try {
      final task = await _apiService.getTaskById(id);

      if (task != null) {
        await _cacheOneTask(task);
      }

      return task;
    } catch (e) {
      print('API indisponible : recherche locale. Erreur : $e');

      final db = await _databaseService.database;

      final result = await db.query(
        'tasks',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (result.isEmpty) {
        return null;
      }

      return Task.fromMap(
        Map<String, dynamic>.from(result.first),
      );
    }
  }

  Future<void> _cacheOneTask(Task task) async {
    final db = await _databaseService.database;

    await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ===========================================================
  // UPDATE
  // ===========================================================

  Future<int> update(Task task) async {
    try {
      await _apiService.updateTask(task);

      return await _updateLocally(task);
    } catch (e) {
      print('API indisponible : modification locale. Erreur : $e');

      return _updateLocally(task);
    }
  }

  Future<int> _updateLocally(Task task) async {
    if (task.id == null) {
      throw ArgumentError(
        'Impossible de modifier une tâche sans identifiant.',
      );
    }

    final db = await _databaseService.database;

    final map = task.toMap();

    return db.update(
      'tasks',
      map,
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // ===========================================================
  // DELETE
  // ===========================================================

  Future<int> delete(int id) async {
    try {
      await _apiService.deleteTask(id);

      return await _deleteLocally(id);
    } catch (e) {
      print('API indisponible : suppression locale. Erreur : $e');

      return _deleteLocally(id);
    }
  }

  Future<int> _deleteLocally(int id) async {
    final db = await _databaseService.database;

    return db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
