import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:to_do_list/models/task.dart';

class TasksDatabase {
  TasksDatabase._();
  static final TasksDatabase instance = TasksDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    } else {
      _database = await createDatabase();
      return _database!;
    }
  }

  Future<Database> createDatabase() async {
    return openDatabase(
      join(await getDatabasesPath(), "tasks_database"),
      version: 1,
      onCreate: (db, version) {
        db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT,
            isCompleted INTEGER NOT NULL DEFAULT 0 
          )
        ''');
      },
    );
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> a = await db.query('tasks');
    final List<Task> tasksList = a.map((e) => Task.fromJson(json: e)).toList();
    return tasksList;
  }

  addTask({required Task task}) async {
    final db = await database;
    await db.insert('tasks', task.toJson());
  }

  completeTask({required Task task}) async {
    final db = await database;
    await db.delete('tasks', where: 'isCompleted = ?', whereArgs: [1]);
  }

  checkTask({required Task task}) async {
    final db = await database;
    await db.update(
      'tasks',
      {'isCompleted': 1},
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }
}
