import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:to_do_list/database/tasks_database.dart';
import 'package:to_do_list/models/task.dart';

class HomeViewModel extends ChangeNotifier {
  final TasksDatabase _database = TasksDatabase.instance;
  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  Future<void> loadTasks() async {
    _tasks = await _database.getAllTasks();
    notifyListeners();
  }

  String? taskNameValidator(String? name) {
    return name == null || name.isEmpty ? "le nom ne peut pas etre vide" : null;
  }

  Future<void> saveTask({
    required GlobalKey<FormState> formKey,
    required TextEditingController nameController,
    required TextEditingController descriptionController,
    required BuildContext context,
    required bool mounted,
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
      await loadTasks();
      notifyListeners();
      if (mounted) {
        // ignore: use_build_context_synchronously
        context.pop();
      }
    }
  }

  Future<void> accomplishTask({required Task task, bool? value}) async {
    final database = _database;
    await database.checkTask(task: task);
    loadTasks();
    await Future.delayed(Duration(milliseconds: 1000), () {
      database.completeTask(task: task);
    });
    loadTasks();
  }
}
