import 'package:flutter/material.dart';
import 'package:to_do_list/database/tasks_database.dart';
import 'package:to_do_list/models/task.dart';

class HomeViewModel extends ChangeNotifier {
  final TasksDatabase _database = TasksDatabase.instance;

  Future<List<Task>> get taskList async => await _database.getAllTasks();

  String? taskNameValidator(String? name) {
    return name == null || name.isEmpty ? "le nom ne peut pas etre vide" : null;
  }

  Future<void> saveTask({
    required GlobalKey<FormState> formKey,
    required TextEditingController nameController,
    required TextEditingController descriptionController,
  }) async {
    if (formKey.currentState!.validate()) {
      final Task task = Task(
        name: nameController.text,
        description: descriptionController.text,
        isCompleted: false,
      );
      final database = _database;
      await database.addTask(task: task);
      nameController.clear();
      descriptionController.clear();
      notifyListeners();
    }
  }

  Future<void> accomplishTask({required Task task, bool? value}) async {
    final database = _database;
    await database.checkTask(task: task);
    notifyListeners();
    // await database.accomplishTask(task: task);
    // notifyListeners();
  }
}
