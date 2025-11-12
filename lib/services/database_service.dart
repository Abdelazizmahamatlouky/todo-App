import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task.dart';
import '../models/category.dart';
import '../models/priority.dart';

class DatabaseService {
  static const String _tasksKey = 'tasks';
  static const String _categoriesKey = 'categories';

  static Future<void> init() async {
    // Initialisation des données par défaut si nécessaire
    await _ensureDefaultCategories();
  }

  static Future<void> _ensureDefaultCategories() async {
    final categories = await getCategories();
    if (categories.isEmpty) {
      await _saveDefaultCategories();
    }
  }

  static Future<void> saveTask(Task task) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getTasks();

    final existingIndex = tasks.indexWhere((t) => t.id == task.id);
    if (existingIndex != -1) {
      tasks[existingIndex] = task;
    } else {
      tasks.add(task);
    }

    await _saveTasksToPrefs(tasks, prefs);
  }

  static Future<List<Task>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = prefs.getString(_tasksKey);

    if (tasksJson == null || tasksJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = json.decode(tasksJson);
      return decoded.map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      return [];
    }
  }

  static Future<Task?> getTask(String id) async {
    final tasks = await getTasks();
    try {
      return tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  static Future<void> deleteTask(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getTasks();

    tasks.removeWhere((task) => task.id == id);
    await _saveTasksToPrefs(tasks, prefs);
  }

  static Future<void> _saveTasksToPrefs(List<Task> tasks, SharedPreferences prefs) async {
    final tasksJson = json.encode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, tasksJson);
  }

  static Future<List<Category>> getCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final categoriesJson = prefs.getString(_categoriesKey);

    if (categoriesJson == null || categoriesJson.isEmpty) {
      return Category.defaultCategories;
    }

    try {
      final List<dynamic> decoded = json.decode(categoriesJson);
      return decoded.map((json) => Category.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error loading categories: $e');
      return Category.defaultCategories;
    }
  }

  static Future<void> _saveDefaultCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final categoriesJson = json.encode(
        Category.defaultCategories.map((c) => c.toJson()).toList()
    );
    await prefs.setString(_categoriesKey, categoriesJson);
  }

  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tasksKey);
    await prefs.remove(_categoriesKey);
  }
}