import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TaskService {
  static const String _key = 'tasks';

  static Future<List<Map<String, dynamic>>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);

    if (data == null) return [];

    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  static Future<void> addTask(Map<String, dynamic> task) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getTasks();

    tasks.add({
      ...task,
      'isDone': false,     
      'doneAt': null,      
    });

    await prefs.setString(_key, jsonEncode(tasks));
  }

  static Future<void> toggleDone(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getTasks();

    final bool current = tasks[index]['isDone'] ?? false;

    tasks[index]['isDone'] = !current;

    if (!current) {
      tasks[index]['doneAt'] = DateTime.now().toIso8601String();
    } else {
      tasks[index]['doneAt'] = null;
    }

    await prefs.setString(_key, jsonEncode(tasks));
  }

  static Future<void> updateTask(
    int index,
    Map<String, dynamic> newTask,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getTasks();

    tasks[index] = {
      ...tasks[index],
      ...newTask,
    };

    await prefs.setString(_key, jsonEncode(tasks));
  }

  static Future<void> deleteTask(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getTasks();

    tasks.removeAt(index);

    await prefs.setString(_key, jsonEncode(tasks));
  }
}
