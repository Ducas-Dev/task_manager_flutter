import 'package:path/path.dart'; import 'package:sqflite/sqflite.dart';

import '../models/task.dart';

class DatabaseService { 
  static final DatabaseService instance = DatabaseService._internal();

DatabaseService._internal();

factory DatabaseService() => instance;

Database? _database;

// =========================================================== // INITIALISATION DE LA BASE DE DONNÉES // ===========================================================

Future<Database> get database async { if (_database != null) { return _database!; }

_database = await _initDatabase();

return _database!;


}

Future<Database> _initDatabase() async { final dbPath = await getDatabasesPath();

final path = join(dbPath, 'task_manager.db');

return await openDatabase(
  path,
  version: 1,
  onCreate: (db, version) async {
    await _createTables(db);
  },
);


}

// =========================================================== // CRÉATION DES TABLES // ===========================================================

Future<void> _createTables(DatabaseExecutor db) async { 
  await db.execute(''' 
    CREATE TABLE tasks ( 
      id INTEGER PRIMARY KEY, 
      title TEXT NOT NULL, 
      description TEXT NOT NULL, 
      priority TEXT NOT NULL, 
      color TEXT NOT NULL, 
      dueDate TEXT ) 
  '''); }


Future<int> insertTask(Task task) async { 
  final db = await database;

  return await db.insert(
    'tasks',
    task.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

}

Future<void> saveTasks(List<Task> tasks) async { 
  final db = await database;
  final batch = db.batch();

  for (final task in tasks) {
    batch.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

await batch.commit(noResult: true);


}


Future<List<Task>> getLocalTasks() async { 
  final db = await database;

  final result = await db.query(
    'tasks',
    orderBy: 'id DESC',
  );

  return result.map((item) {
    return Task.fromMap(item);
  }).toList();


}


Future<Task?> getTaskById(int id) async { 
  final db = await database;

  final result = await db.query(
    'tasks',
    where: 'id = ?',
    whereArgs: [id],
    limit: 1,
  );

  if (result.isEmpty) {
    return null;
  }

  return Task.fromMap(result.first);


}

Future<int> updateTask(Task task) async { final db = await database;

return await db.update(
  'tasks',
  task.toMap(),
  where: 'id = ?',
  whereArgs: [task.id],
);


}

// =========================================================== // SUPPRIMER UNE TÂCHE // ===========================================================

Future<int> deleteTask(int id) async { final db = await database;

return await db.delete(
  'tasks',
  where: 'id = ?',
  whereArgs: [id],
);


}

// =========================================================== // SUPPRIMER TOUTES LES TÂCHES // ===========================================================

Future<void> deleteAllTasks() async { final db = await database;

await db.delete('tasks');


}

// =========================================================== // COMPTER LES TÂCHES // ===========================================================

Future<int> countTasks() async { final db = await database;

final result = await db.rawQuery(
  'SELECT COUNT(*) as total FROM tasks',
);

return Sqflite.firstIntValue(result) ?? 0;


}

// =========================================================== // FERMER LA BASE DE DONNÉES // ===========================================================

Future<void> closeDatabase() async { if (_database != null) { await _database!.close(); _database = null; } } }