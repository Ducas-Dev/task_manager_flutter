//import 'dart:async';
//import 'dart:convert';
//import 'dart:io';

//import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static final DatabaseService instance =
      DatabaseService._internal();

  DatabaseService._internal();

  factory DatabaseService() => instance;

  Database? _database;

  static const Duration requestTimeout =
      Duration(seconds: 10);

  // ===========================================================
  // BASE DE DONNÉES SQLITE
  // ===========================================================

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final dbPath = join(
      databasePath,
      'task_manager.db',
    );

    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await _createTables(db);
      },

    );
  }

  // ===========================================================
  // CRÉATION DES TABLES
  // ===========================================================

  Future<void> _createTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL DEFAULT '',
        photo TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        priority TEXT NOT NULL,
        due_date TEXT
      )
    ''');
  }
  // ===========================================================
  // CONNEXION UTILISATEUR
  // ===========================================================

  Future<Map<String, dynamic>?> loginUser(
      String username,
      String password,
    ) async {
      final db = await database;

      final result = await db.query(
        'users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );

      if (result.isNotEmpty) {
        return result.first;
      }

      return null;
    }


}