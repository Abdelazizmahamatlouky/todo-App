// providers/task_provider.dart
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/priority.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  TaskProvider() {
    loadTasks();
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    _tasks = await DatabaseService.getTasks();

    // Nettoyer les IDs de notification non utilisés
    final activeTaskIds = _tasks.map((task) => task.id).toSet();
    NotificationService.cleanupNotificationIds(activeTaskIds);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await DatabaseService.saveTask(task);

    if (task.hasReminder && !task.isCompleted) {
      await NotificationService.scheduleTaskReminder(task);
    }

    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final oldTask = _tasks[index];
      _tasks[index] = task;
      await DatabaseService.saveTask(task);

      // Mettre à jour les notifications
      await NotificationService.updateTaskReminder(oldTask, task);

      // Si la tâche vient d'être terminée, montrer une notification
      if (!oldTask.isCompleted && task.isCompleted) {
        await _showTaskCompletedNotification(task);
      }

      notifyListeners();
    }
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    await DatabaseService.deleteTask(taskId);

    // Annuler toutes les notifications pour cette tâche
    await NotificationService.cancelTaskReminders(taskId);

    notifyListeners();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      updatedAt: DateTime.now(),
    );
    await updateTask(updatedTask);
  }

  List<Task> getCompletedTasks() {
    return _tasks.where((task) => task.isCompleted).toList();
  }

  List<Task> getPendingTasks() {
    return _tasks.where((task) => !task.isCompleted).toList();
  }

  List<Task> getTasksByPriority(Priority priority) {
    return _tasks.where((task) => task.priority == priority).toList();
  }

  List<Task> getTasksByCategory(String categoryId) {
    return _tasks.where((task) => task.category.id == categoryId).toList();
  }

  List<Task> getTodayTasks() {
    final now = DateTime.now();
    return _tasks.where((task) =>
    task.dueDate.year == now.year &&
        task.dueDate.month == now.month &&
        task.dueDate.day == now.day).toList();
  }

  List<Task> getOverdueTasks() {
    final now = DateTime.now();
    return _tasks.where((task) =>
    !task.isCompleted &&
        task.dueDate.isBefore(DateTime(now.year, now.month, now.day))
    ).toList();
  }

  List<Task> getUpcomingTasks() {
    final now = DateTime.now();
    final nextWeek = now.add(Duration(days: 7));
    return _tasks.where((task) =>
    !task.isCompleted &&
        task.dueDate.isAfter(now) &&
        task.dueDate.isBefore(nextWeek)
    ).toList();
  }

  int get totalTasksCount => _tasks.length;
  int get completedTasksCount => getCompletedTasks().length;
  int get pendingTasksCount => getPendingTasks().length;
  int get todayTasksCount => getTodayTasks().length;
  int get overdueTasksCount => getOverdueTasks().length;
  int get upcomingTasksCount => getUpcomingTasks().length;

  // Vérifier les tâches en retard
  void checkOverdueTasks() {
    final overdueTasks = getOverdueTasks();
    for (final task in overdueTasks) {
      print('Tâche en retard: ${task.title}');
    }
  }

  // Méthode pour programmer les rappels pour toutes les tâches
  Future<void> scheduleAllTaskReminders() async {
    for (final task in _tasks) {
      if (task.hasReminder && !task.isCompleted) {
        await NotificationService.scheduleTaskReminder(task);
      }
    }
    print('✅ Tous les rappels ont été programmés');
  }

  // Méthode pour vérifier et reprogrammer tous les rappels
  Future<void> rescheduleAllReminders() async {
    await NotificationService.rescheduleAllReminders(_tasks);
  }

  // Méthode pour obtenir les statistiques détaillées
  Map<String, dynamic> getTaskStatistics() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(Duration(days: 1));

    final todayTasks = _tasks.where((task) {
      final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      return taskDate == today;
    }).toList();

    final tomorrowTasks = _tasks.where((task) {
      final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      return taskDate == tomorrow;
    }).toList();

    final highPriorityTasks = _tasks.where((task) => task.priority == Priority.high).toList();
    final highPriorityPending = highPriorityTasks.where((task) => !task.isCompleted).length;

    return {
      'total': _tasks.length,
      'completed': getCompletedTasks().length,
      'pending': getPendingTasks().length,
      'overdue': getOverdueTasks().length,
      'today': todayTasks.length,
      'tomorrow': tomorrowTasks.length,
      'highPriorityPending': highPriorityPending,
      'withReminders': _tasks.where((task) => task.hasReminder).length,
    };
  }

  // Méthode pour rechercher des tâches
  List<Task> searchTasks(String query) {
    if (query.isEmpty) return _tasks;

    final lowercaseQuery = query.toLowerCase();
    return _tasks.where((task) {
      return task.title.toLowerCase().contains(lowercaseQuery) ||
          task.description.toLowerCase().contains(lowercaseQuery) ||
          task.category.name.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Méthode pour obtenir les tâches par période
  List<Task> getTasksForPeriod(DateTime startDate, DateTime endDate) {
    return _tasks.where((task) {
      return task.dueDate.isAfter(startDate) && task.dueDate.isBefore(endDate);
    }).toList();
  }

  // Méthode pour obtenir les tâches récentes (modifiées récemment)
  List<Task> getRecentTasks({int limit = 5}) {
    final sortedTasks = List<Task>.from(_tasks)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return sortedTasks.take(limit).toList();
  }

  // Méthode pour vérifier l'état des notifications
  Future<void> checkNotificationStatus() async {
    final pendingCount = await NotificationService.getScheduledNotificationsCount();
    print('📊 Statut des notifications: $pendingCount notification(s) en attente');

    final tasksWithReminders = _tasks.where((task) => task.hasReminder && !task.isCompleted).length;
    print('📝 Tâches avec rappels activés: $tasksWithReminders');
  }

  // MÉTHODE CORRIGÉE : Afficher une notification de tâche terminée
  Future<void> _showTaskCompletedNotification(Task task) async {
    try {
      await NotificationService.showInstantNotification(
        title: '✅ Tâche terminée: ${task.title}',
        body: 'Félicitations ! Vous avez terminé "${task.title}"',
        taskId: task.id,
      );
      print('🎉 Notification de tâche terminée affichée pour: ${task.title}');
    } catch (e) {
      print('❌ Erreur affichage notification tâche terminée: $e');
    }
  }

  // NOUVELLE MÉTHODE : Afficher une notification de tâche en retard
  Future<void> _showTaskOverdueNotification(Task task) async {
    try {
      await NotificationService.showInstantNotification(
        title: '⚠️ Tâche en retard: ${task.title}',
        body: 'La tâche "${task.title}" était due le ${_formatDateTime(task.dueDate)}',
        taskId: task.id,
      );
      print('⏰ Notification de tâche en retard affichée pour: ${task.title}');
    } catch (e) {
      print('❌ Erreur affichage notification tâche en retard: $e');
    }
  }

  // Méthode utilitaire pour formater la date
  String _formatDateTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);

    String datePart;
    if (taskDate == today) {
      datePart = "Aujourd'hui";
    } else if (taskDate == today.add(const Duration(days: 1))) {
      datePart = 'Demain';
    } else {
      datePart = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }

    final timePart = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return '$datePart à $timePart';
  }

  // NOUVELLE MÉTHODE : Vérifier et notifier les tâches en retard
  Future<void> checkAndNotifyOverdueTasks() async {
    final overdueTasks = getOverdueTasks();
    for (final task in overdueTasks) {
      await _showTaskOverdueNotification(task);
    }
    if (overdueTasks.isNotEmpty) {
      print('📢 ${overdueTasks.length} notification(s) de retard envoyée(s)');
    }
  }

  // NOUVELLE MÉTHODE : Obtenir les tâches par statut de rappel
  List<Task> getTasksWithReminders() {
    return _tasks.where((task) => task.hasReminder).toList();
  }

  List<Task> getTasksWithoutReminders() {
    return _tasks.where((task) => !task.hasReminder).toList();
  }

  // NOUVELLE MÉTHODE : Activer/désactiver les rappels pour une tâche
  Future<void> toggleTaskReminder(String taskId, bool hasReminder) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final oldTask = _tasks[index];
      final updatedTask = oldTask.copyWith(
        hasReminder: hasReminder,
        updatedAt: DateTime.now(),
      );

      await updateTask(updatedTask);

      if (hasReminder) {
        print('🔔 Rappels activés pour: ${oldTask.title}');
      } else {
        print('🔕 Rappels désactivés pour: ${oldTask.title}');
      }
    }
  }

  // NOUVELLE MÉTHODE : Obtenir le nombre de tâches par priorité
  Map<Priority, int> getTasksCountByPriority() {
    final counts = <Priority, int>{};
    for (final priority in Priority.values) {
      counts[priority] = getTasksByPriority(priority).length;
    }
    return counts;
  }

  // NOUVELLE MÉTHODE : Obtenir le nombre de tâches par catégorie
  Map<String, int> getTasksCountByCategory() {
    final counts = <String, int>{};
    for (final task in _tasks) {
      final categoryName = task.category.name;
      counts[categoryName] = (counts[categoryName] ?? 0) + 1;
    }
    return counts;
  }

  // NOUVELLE MÉTHODE : Filtrer les tâches par multiple critères
  List<Task> filterTasks({
    List<Priority>? priorities,
    List<String>? categoryIds,
    bool? isCompleted,
    DateTime? startDate,
    DateTime? endDate,
    bool? hasReminder,
  }) {
    return _tasks.where((task) {
      // Filtre par priorité
      if (priorities != null && priorities.isNotEmpty) {
        if (!priorities.contains(task.priority)) return false;
      }

      // Filtre par catégorie
      if (categoryIds != null && categoryIds.isNotEmpty) {
        if (!categoryIds.contains(task.category.id)) return false;
      }

      // Filtre par statut de complétion
      if (isCompleted != null && task.isCompleted != isCompleted) {
        return false;
      }

      // Filtre par date
      if (startDate != null && task.dueDate.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && task.dueDate.isAfter(endDate)) {
        return false;
      }

      // Filtre par rappel
      if (hasReminder != null && task.hasReminder != hasReminder) {
        return false;
      }

      return true;
    }).toList();
  }

  // NOUVELLE MÉTHODE : Trier les tâches
  List<Task> sortTasks({
    required String sortBy,
    bool ascending = true,
  }) {
    final sortedTasks = List<Task>.from(_tasks);

    sortedTasks.sort((a, b) {
      int result;
      switch (sortBy) {
        case 'title':
          result = a.title.compareTo(b.title);
          break;
        case 'dueDate':
          result = a.dueDate.compareTo(b.dueDate);
          break;
        case 'priority':
          result = a.priority.value.compareTo(b.priority.value);
          break;
        case 'createdAt':
          result = a.createdAt.compareTo(b.createdAt);
          break;
        case 'updatedAt':
          result = a.updatedAt.compareTo(b.updatedAt);
          break;
        case 'category':
          result = a.category.name.compareTo(b.category.name);
          break;
        default:
          result = a.dueDate.compareTo(b.dueDate);
      }
      return ascending ? result : -result;
    });

    return sortedTasks;
  }

  // NOUVELLE MÉTHODE : Obtenir les tâches urgentes (échéance aujourd'hui + haute priorité)
  List<Task> getUrgentTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    return _tasks.where((task) {
      final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      final isTodayOrTomorrow = taskDate == today || taskDate == tomorrow;
      final isHighPriority = task.priority == Priority.high;
      final isNotCompleted = !task.isCompleted;

      return isTodayOrTomorrow && isHighPriority && isNotCompleted;
    }).toList();
  }

  // NOUVELLE MÉTHODE : Calculer le taux de complétion
  double getCompletionRate() {
    if (_tasks.isEmpty) return 0.0;
    return completedTasksCount / totalTasksCount;
  }

  // NOUVELLE MÉTHODE : Obtenir les statistiques avancées
  Map<String, dynamic> getAdvancedStatistics() {
    final stats = getTaskStatistics();
    final completionRate = getCompletionRate();
    final urgentTasks = getUrgentTasks().length;
    final tasksWithReminders = getTasksWithReminders().length;

    return {
      ...stats,
      'completionRate': completionRate,
      'urgentTasks': urgentTasks,
      'tasksWithReminders': tasksWithReminders,
      'completionPercentage': (completionRate * 100).round(),
    };
  }
}