import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Task> _tasks = [];
  bool _isLoading = false;
  String _filter = 'all'; // 'all' | 'done' | 'pending'

  List<Task> get tasks => _filteredTasks();
  bool get isLoading => _isLoading;
  String get filter => _filter;

  int get totalTasks   => _tasks.length;
  int get doneTasks    => _tasks.where((t) => t.isDone).length;
  int get pendingTasks => _tasks.where((t) => !t.isDone).length;

  List<Task> _filteredTasks() {
    switch (_filter) {
      case 'done':
        return _tasks.where((t) => t.isDone).toList();
      case 'pending':
        return _tasks.where((t) => !t.isDone).toList();
      default:
        return _tasks;
    }
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await _db.getAllTasks();
    } catch (e) {
      debugPrint('Erreur chargement tâches : $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(Task task) async {
    await _db.insertTask(task);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _db.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
    await loadTasks();
  }

  Future<void> toggleDone(int id, bool isDone) async {
    await _db.toggleTaskDone(id, isDone);
    await loadTasks();
  }
}