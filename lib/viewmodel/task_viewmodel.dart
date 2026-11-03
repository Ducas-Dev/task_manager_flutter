import 'package:flutter/foundation.dart';

import 'package:task_manager/models/task.dart';
import 'package:task_manager/repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _repository;

  TaskViewModel({
    TaskRepository? repository,
  }) : _repository =
            repository ?? TaskRepository();


  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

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
  // FORM VALUES
  // ===========================================================

  String _priority = 'Normale';

  String get priority => _priority;


  DateTime? _dueDate;

  DateTime? get dueDate => _dueDate;


  // ===========================================================
  // SET PRIORITY
  // ===========================================================

  void setPriority(String value) {
    _priority = value;

    notifyListeners();
  }


  // ===========================================================
  // SET DUE DATE
  // ===========================================================

  void setDueDate(DateTime? value) {
    _dueDate = value;

    notifyListeners();
  }

  // ===========================================================
  // LOAD TASKS
  // ===========================================================

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      _tasks = await _repository.getAll();
    } catch (e) {
      //print('Erreur lors du chargement des tâches : $e');
      _errorMessage = e.toString();
    }

    _isLoading = false;

    notifyListeners();
  }

  // ===========================================================
  // CREATE
  // ===========================================================

  Future<bool> addTask({
    required String title,
    required String description,
  }) async {
    try {
      _errorMessage = null;

      // Validation
      if (title.trim().isEmpty) {
        _errorMessage =
            'Le titre est obligatoire';

        notifyListeners();

        return false;
      }

      if (description.trim().isEmpty) {
        _errorMessage =
            'La description est obligatoire';

        notifyListeners();

        return false;
      }

      final task = Task(
        title: title.trim(),
        description: description.trim(),
        priority: _priority,
        color: _priority == 'Haute'
            ? 'red'
            : _priority == 'Normale'
                ? 'orange'
                : 'green',
        dueDate: _dueDate,
      );

      await _repository.insert(task);

      await loadTasks();

      return true;
    } catch (e) {
      _errorMessage = e.toString();

      notifyListeners();

      return false;
    }
  }

  // ===========================================================
  // UPDATE
  // ===========================================================

  Future<bool> updateTask(Task task) async {
    try {
      _errorMessage = null;

      await _repository.update(task);

      await loadTasks();

      return true;
    } catch (e) {
      _errorMessage = e.toString();

      notifyListeners();

      return false;
    }
  }

  // ===========================================================
  // DELETE
  // ===========================================================

  Future<bool> deleteTask(int id) async {
    try {
      _errorMessage = null;

      await _repository.delete(id);

      await loadTasks();

      return true;
    } catch (e) {
      _errorMessage = e.toString();

      notifyListeners();

      return false;
    }
  }

  // ===========================================================
  // RESET FORM
  // ===========================================================

  void resetForm() {
    _priority = 'Normale';
    _dueDate = null;
    _errorMessage = null;

    notifyListeners();
  }
}

