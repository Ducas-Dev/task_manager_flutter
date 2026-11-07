import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/api_service.dart';

class TaskRepository {
  final ApiService _apiService;

  TaskRepository({
    ApiService? apiService,
  }) : _apiService = apiService ?? ApiService();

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

      if (createdTask.id == null) {
        throw Exception(
          "L'API n'a pas retourné l'identifiant de la tâche.",
        );
      }

      return createdTask.id!;
    } catch (e) {
      print('Erreur de création via API : $e');
      rethrow;
    }
  }

  // ===========================================================
  // READ ALL
  // ===========================================================

  Future<List<Task>> getAll() async {
    try {
      final tasks = await _apiService.getTasks();

      //print('Nombre de tâches récupérées : ${tasks.length}');

      return tasks;
    } catch (e) {
      //print('Erreur de récupération via API : $e');
      rethrow;
    }
  }

  // ===========================================================
  // READ ONE
  // ===========================================================

  Future<Task?> getById(int id) async {
    try {
      return await _apiService.getTaskById(id);
    } catch (e) {
      print('Erreur de récupération de la tâche $id : $e');
      rethrow;
    }
  }

  // ===========================================================
  // UPDATE
  // ===========================================================

  Future<int> update(Task task) async {
    try {
      if (task.id == null) {
        throw ArgumentError(
          'Impossible de modifier une tâche sans identifiant.',
        );
      }

      await _apiService.updateTask(task);

      return 1;
    } catch (e) {
      print('Erreur de modification via API : $e');
      rethrow;
    }
  }

  // ===========================================================
  // DELETE
  // ===========================================================

  Future<int> delete(int id) async {
    try {
      await _apiService.deleteTask(id);

      return 1;
    } catch (e) {
      print('Erreur de suppression via API : $e');
      rethrow;
    }
  }
}
