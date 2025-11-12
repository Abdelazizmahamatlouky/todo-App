// services/notification_service.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/task.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static final Set<int> _usedNotificationIds = {};
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) return;

    try {
      // Initialiser timezone avec les données locales
      tz.initializeTimeZones();

      // FORCER le fuseau horaire local
      final String localTimeZone = await _getLocalTimeZone();
      print('🌍 Fuseau horaire détecté: $localTimeZone');

      // Configuration Android
      const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      // Configuration iOS
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialiser le plugin
      await _notificationsPlugin.initialize(
        settings,
        onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) {
          print('📱 Notification cliquée: ${notificationResponse.payload}');
        },
      );

      // Configurer les canaux Android
      await _configureAndroidChannels();

      // Demander les permissions
      await requestPermissions();

      _isInitialized = true;

      // AFFICHER LES INFORMATIONS DE TEMPS
      await _logCurrentTimeInfo();

      print('✅ Service de notifications initialisé avec succès');

    } catch (e) {
      print('❌ Erreur lors de l\'initialisation des notifications: $e');
    }
  }

  // MÉTHODE CRITIQUE: Obtenir le fuseau horaire local
  static Future<String> _getLocalTimeZone() async {
    try {
      // Méthode fiable pour obtenir le fuseau local
      final location = tz.local;
      return location.name;
    } catch (e) {
      print('❌ Erreur détection fuseau horaire: $e');
      return 'UTC'; // Fallback
    }
  }

  static Future<void> _logCurrentTimeInfo() async {
    try {
      final deviceTime = DateTime.now();
      final tzTime = tz.TZDateTime.now(tz.local);

      print('=== INFORMATIONS TEMPS ===');
      print('📱 Heure du téléphone: ${_formatDateTimeDetailed(deviceTime)}');
      print('🌍 Heure timezone: ${_formatDateTimeDetailed(tzTime.toLocal())}');
      print('⏰ Décalage device: ${deviceTime.timeZoneOffset}');
      print('📍 Fuseau local: ${tz.local.name}');
      print('==========================');
    } catch (e) {
      print('❌ Erreur log time info: $e');
    }
  }

  static Future<void> _configureAndroidChannels() async {
    try {
      // Pattern de vibration
      final Int64List vibrationPattern = Int64List.fromList([0, 1000, 500, 1000]);

      // Canal principal pour les rappels de tâches
      final AndroidNotificationChannel reminderChannel = AndroidNotificationChannel(
        'task_reminder_channel', // ID du canal
        'Rappels de tâches', // Nom du canal
        description: 'Notifications pour les rappels de tâches importantes',
        importance: Importance.max, // CRITICAL: Importance.max
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('notification'),
        enableVibration: true,
        vibrationPattern: vibrationPattern,
        showBadge: true,
        ledColor: const Color(0xFF42A5F5),
      );

      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
      _notificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      if (androidPlugin != null) {
        await androidPlugin.createNotificationChannel(reminderChannel);
        print('✅ Canal Android configuré avec succès');
      }
    } catch (e) {
      print('❌ Erreur configuration canaux Android: $e');
    }
  }

  // GÉNÉRATION D'ID
  static int _generateNotificationId(String taskId, String suffix) {
    final combinedId = '${taskId}_$suffix';
    int hash = combinedId.hashCode;
    int id = (hash & 0x7FFFFFFF) % 2147483647;

    while (_usedNotificationIds.contains(id)) {
      id = (id + 1) % 2147483647;
    }

    _usedNotificationIds.add(id);
    return id;
  }

  // MÉTHODE PRINCIPALE CORRIGÉE
  static Future<void> scheduleTaskReminder(Task task) async {
    if (!task.hasReminder || task.isCompleted) {
      print('❌ Rappel non programmé: tâche sans rappel ou déjà terminée');
      return;
    }

    try {
      // OBTENIR L'HEURE ACTUELLE CORRECTE
      final now = DateTime.now();
      final dueDate = task.dueDate;

      print('🎯 DÉBUT Programmation rappels pour: "${task.title}"');
      print('⏰ Date d\'échéance: ${_formatDateTimeDetailed(dueDate)}');
      print('🕒 Maintenant: ${_formatDateTimeDetailed(now)}');
      print('⏳ Temps restant: ${dueDate.difference(now)}');

      // INTERVALLES DE RAPPEL RÉDUITS POUR LES TESTS
      final List<Duration> reminderIntervals = [
        const Duration(seconds: 30),  // 30 secondes (pour test)
        const Duration(minutes: 1),   // 1 minute
        const Duration(minutes: 2),   // 2 minutes
        const Duration(minutes: 5),   // 5 minutes
      ];

      int scheduledCount = 0;

      // PROGRAMMER LES RAPPELS
      for (final interval in reminderIntervals) {
        final reminderTime = dueDate.subtract(interval);

        // VÉRIFICATION SIMPLIFIÉE DU TEMPS
        if (reminderTime.isAfter(now)) {
          await _scheduleSingleReminder(task, reminderTime, interval);
          scheduledCount++;
          print('✅ Rappel programmé: ${_getIntervalText(interval)} - ${_formatDateTimeDetailed(reminderTime)}');
        } else {
          print('⏩ Rappel ignoré (déjà passé): ${_getIntervalText(interval)}');
        }
      }

      // PROGRAMMER LA NOTIFICATION À L'ÉCHÉANCE EXACTE
      if (dueDate.isAfter(now)) {
        await _scheduleExactDueDateReminder(task, dueDate);
        scheduledCount++;
        print('🎯 Notification d\'échéance programmée: ${_formatDateTimeDetailed(dueDate)}');
      }

      if (scheduledCount == 0) {
        print('⚠️ Aucun rappel programmé - toutes les dates sont passées');

        // Si l'échéance est très proche, envoyer une notification instantanée
        if (dueDate.isBefore(now.add(const Duration(minutes: 5))) && dueDate.isAfter(now)) {
          await showInstantNotification(
            title: '⏰ Échéance imminente: ${task.title}',
            body: 'Votre tâche "${task.title}" arrive à échéance bientôt!',
            taskId: task.id,
          );
        }
      } else {
        print('📊 RÉSULTAT: $scheduledCount notification(s) programmée(s)');
      }

      // AFFICHER LES NOTIFICATIONS EN ATTENTE
      await _logPendingNotifications();

    } catch (e) {
      print('❌ ERREUR CRITIQUE lors de la programmation: $e');
      // Tenter une méthode de secours
      await _scheduleEmergencyReminder(task);
    }
  }

  // MÉTHODE DE SECOURS POUR LES URGENCES
  static Future<void> _scheduleEmergencyReminder(Task task) async {
    try {
      final now = DateTime.now();
      final dueDate = task.dueDate;

      print('🚨 DÉBUT Méthode de secours pour: "${task.title}"');

      // Programmer pour dans 1 minute
      final testTime = now.add(const Duration(minutes: 1));

      final notificationId = _generateNotificationId(task.id, 'emergency');

      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'task_reminder_channel',
        'Rappels de tâches',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        sound: 'default',
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        notificationId,
        '🚨 TEST URGENT: ${task.title}',
        'Ceci est un test de notification urgente',
        tz.TZDateTime.from(testTime, tz.local),
        details,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'emergency_${task.id}',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      print('🚨 Notification de secours programmée pour: ${_formatDateTimeDetailed(testTime)}');
    } catch (e) {
      print('❌ ÉCHEC méthode de secours: $e');
    }
  }

  // MÉTHODE CORRIGÉE POUR PROGRAMMER UN RAPPEL
  static Future<void> _scheduleSingleReminder(
      Task task, DateTime scheduledTime, Duration interval) async {
    try {
      final String intervalKey = _getIntervalKey(interval);
      final int notificationId = _generateNotificationId(task.id, intervalKey);

      // CONFIGURATION ANDROID SIMPLIFIÉE MAIS EFFICACE
      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'task_reminder_channel',
        'Rappels de tâches',
        channelDescription: 'Notifications pour les rappels de tâches',
        importance: Importance.max, // CRITICAL
        priority: Priority.high,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('notification'),
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
        colorized: true,
        color: const Color(0xFF42A5F5),
        autoCancel: true,
        timeoutAfter: 60000,
        showWhen: true,
      );

      // CONFIGURATION iOS
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        sound: 'default',
        badgeNumber: 1,
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final String timeLeft = _getTimeLeftText(interval);
      final String formattedTime = _formatDateTime(task.dueDate);

      final String notificationBody = '''
📅 Échéance: $formattedTime
⏰ $timeLeft
🏷️ Catégorie: ${task.category.name}
🎯 Priorité: ${task.priority.displayName}''';

      // CONVERSION CORRECTE DU TEMPS
      final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

      // PROGRAMMER LA NOTIFICATION
      await _notificationsPlugin.zonedSchedule(
        notificationId,
        '📋 ${_getReminderTitle(interval)}: ${task.title}',
        notificationBody,
        tzScheduledTime,
        details,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'task_${task.id}_$intervalKey',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // CRITICAL
      );

      print('🔔 Notification programmée avec succès:');
      print('   📋 ID: $notificationId');
      print('   ⏰ Heure: ${_formatDateTimeDetailed(scheduledTime)}');
      print('   ⏳ Intervalle: ${_getIntervalText(interval)}');

    } catch (e) {
      print('❌ Erreur programmation notification: $e');
    }
  }

  static Future<void> _scheduleExactDueDateReminder(Task task, DateTime dueDate) async {
    try {
      final int notificationId = _generateNotificationId(task.id, 'exact');

      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'task_reminder_channel',
        'Rappels de tâches',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('notification'),
        enableVibration: true,
        colorized: true,
        color: const Color(0xFFFF3B30),
        autoCancel: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        sound: 'default',
        badgeNumber: 1,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final String formattedTime = _formatDateTime(task.dueDate);

      // CONVERSION CORRECTE
      final tzDueDate = tz.TZDateTime.from(dueDate, tz.local);

      await _notificationsPlugin.zonedSchedule(
        notificationId,
        '🚨 ÉCHÉANCE: ${task.title}',
        'La tâche "${task.title}" arrive à échéance maintenant! ($formattedTime)',
        tzDueDate,
        details,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'task_${task.id}_exact',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      print('🎯 Notification d\'échéance programmée avec succès');
    } catch (e) {
      print('❌ Erreur programmation notification d\'échéance: $e');
    }
  }

  // MÉTHODE DE TEST FIABLE
  static Future<void> scheduleTestNotification() async {
    try {
      final testTime = DateTime.now().add(const Duration(seconds: 30)); // 30 secondes
      final int notificationId = _generateNotificationId('test', 'immediate');

      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'task_reminder_channel',
        'Rappels de tâches',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        sound: 'default',
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final tzTestTime = tz.TZDateTime.from(testTime, tz.local);

      await _notificationsPlugin.zonedSchedule(
        notificationId,
        '🧪 TEST IMMÉDIAT',
        'Cette notification de test devrait apparaître dans 30 secondes! ✅',
        tzTestTime,
        details,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'test_immediate',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      print('🧪 TEST programmé pour: ${_formatDateTimeDetailed(testTime)}');
      print('🔔 Le son et la vibration devraient fonctionner!');

    } catch (e) {
      print('❌ Erreur test notification: $e');
    }
  }

  // MÉTHODE POUR NOTIFICATION INSTANTANÉE (débogage)
  static Future<void> showInstantNotification({
    required String title,
    required String body,
    String? taskId,
  }) async {
    try {
      final String id = taskId ?? 'instant_${DateTime.now().millisecondsSinceEpoch}';
      final int notificationId = _generateNotificationId(id, 'instant');

      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'task_reminder_channel',
        'Rappels de tâches',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        colorized: true,
        color: const Color(0xFF34C759),
        autoCancel: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        sound: 'default',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        notificationId,
        title,
        body,
        details,
        payload: taskId != null ? 'task_$taskId' : null,
      );

      print('✅ Notification instantanée affichée: $title');
      print('🔔 Son et vibration activés!');

    } catch (e) {
      print('❌ Erreur notification instantanée: $e');
    }
  }

  // RESTE DES MÉTHODES (inchangées mais nécessaires)
  static Future<void> _logPendingNotifications() async {
    try {
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      print('📋 Notifications en attente: ${pending.length}');
      for (final notification in pending) {
        print('   - ID: ${notification.id}, Titre: ${notification.title}');
      }
    } catch (e) {
      print('❌ Erreur récupération notifications: $e');
    }
  }

  // Méthodes utilitaires pour les intervalles
  static String _getIntervalKey(Duration interval) {
    if (interval.inDays >= 1) return '1j';
    if (interval.inHours >= 1) return '1h';
    if (interval.inMinutes >= 30) return '30min';
    if (interval.inMinutes >= 5) return '5min';
    if (interval.inMinutes >= 2) return '2min';
    if (interval.inMinutes >= 1) return '1min';
    return '30sec';
  }

  static String _getIntervalText(Duration interval) {
    if (interval.inDays >= 1) return '1 jour avant';
    if (interval.inHours >= 1) return '1 heure avant';
    if (interval.inMinutes >= 30) return '30 minutes avant';
    if (interval.inMinutes >= 5) return '5 minutes avant';
    if (interval.inMinutes >= 2) return '2 minutes avant';
    if (interval.inMinutes >= 1) return '1 minute avant';
    return '30 secondes avant';
  }

  static String _getReminderTitle(Duration interval) {
    if (interval.inDays >= 1) return 'Rappel - 1 jour';
    if (interval.inHours >= 1) return 'Rappel - 1 heure';
    if (interval.inMinutes >= 30) return 'Rappel - 30 minutes';
    if (interval.inMinutes >= 5) return 'Rappel - 5 minutes';
    if (interval.inMinutes >= 2) return 'Rappel - 2 minutes';
    if (interval.inMinutes >= 1) return 'Rappel - 1 minute';
    return 'Rappel - 30 secondes';
  }

  static String _getTimeLeftText(Duration interval) {
    if (interval.inDays >= 1) return 'Dans 1 jour';
    if (interval.inHours >= 1) return 'Dans 1 heure';
    if (interval.inMinutes >= 30) return 'Dans 30 minutes';
    if (interval.inMinutes >= 5) return 'Dans 5 minutes';
    if (interval.inMinutes >= 2) return 'Dans 2 minutes';
    if (interval.inMinutes >= 1) return 'Dans 1 minute';
    return 'Dans 30 secondes';
  }

  static String _formatDateTime(DateTime date) {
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

  static String _formatDateTimeDetailed(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
  }

  // Gestion des annulations
  static Future<void> cancelTaskReminders(String taskId) async {
    try {
      final reminders = ['30sec', '1min', '2min', '5min', '30min', '1h', '1j', 'exact', 'emergency'];
      int cancelledCount = 0;

      for (final suffix in reminders) {
        final int notificationId = _generateNotificationId(taskId, suffix);
        await _notificationsPlugin.cancel(notificationId);
        _usedNotificationIds.remove(notificationId);
        cancelledCount++;
      }

      print('✅ $cancelledCount rappel(s) annulé(s) pour la tâche: $taskId');
    } catch (e) {
      print('❌ Erreur annulation rappels: $e');
    }
  }

  static Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
      _usedNotificationIds.clear();
      print('✅ Toutes les notifications annulées');
    } catch (e) {
      print('❌ Erreur annulation totale: $e');
    }
  }

  static Future<void> updateTaskReminder(Task oldTask, Task newTask) async {
    print('🔄 Mise à jour des rappels pour: "${oldTask.title}" → "${newTask.title}"');
    await cancelTaskReminders(oldTask.id);
    if (newTask.hasReminder && !newTask.isCompleted) {
      await scheduleTaskReminder(newTask);
    }
  }

  static Future<void> rescheduleAllReminders(List<Task> tasks) async {
    print('🔄 Reprogrammation de tous les rappels...');
    await cancelAllNotifications();

    int scheduledCount = 0;
    for (final task in tasks) {
      if (task.hasReminder && !task.isCompleted) {
        await scheduleTaskReminder(task);
        scheduledCount++;
      }
    }

    print('✅ $scheduledCount tâche(s) avec rappels reprogrammés');
  }

  // Permissions
  static Future<bool> requestPermissions() async {
    try {
      bool androidGranted = true;

      final IOSFlutterLocalNotificationsPlugin? iosPlugin =
      _notificationsPlugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

      bool iosGranted = false;
      if (iosPlugin != null) {
        final bool? result = await iosPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        iosGranted = result == true;
        print('📱 Permissions iOS: $iosGranted');
      }

      final granted = androidGranted || iosGranted;
      print('🔐 Permissions notifications: $granted');
      return granted;
    } catch (e) {
      print('❌ Erreur demande permissions: $e');
      return false;
    }
  }

  static Future<void> setupNotificationChannels() async {
    await _configureAndroidChannels();
  }

  // Autres méthodes utilitaires
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _notificationsPlugin.pendingNotificationRequests();
    } catch (e) {
      print('❌ Erreur récupération notifications: $e');
      return [];
    }
  }

  static Future<bool> isNotificationScheduled(String taskId) async {
    try {
      final int notificationId = _generateNotificationId(taskId, '1min');
      final List<PendingNotificationRequest> pendingNotifications =
      await _notificationsPlugin.pendingNotificationRequests();
      return pendingNotifications.any((notification) => notification.id == notificationId);
    } catch (e) {
      print('❌ Erreur vérification notification: $e');
      return false;
    }
  }

  static Future<int> getScheduledNotificationsCount() async {
    try {
      final List<PendingNotificationRequest> pendingNotifications =
      await _notificationsPlugin.pendingNotificationRequests();
      return pendingNotifications.length;
    } catch (e) {
      print('❌ Erreur récupération notifications programmées: $e');
      return 0;
    }
  }

  static void cleanupNotificationIds(Set<String> activeTaskIds) {
    final suffixes = ['30sec', '1min', '2min', '5min', '30min', '1h', '1j', 'exact'];
    final activeNotificationIds = activeTaskIds
        .expand((id) => suffixes.map((suffix) => _generateNotificationId(id, suffix)))
        .toSet();

    _usedNotificationIds.removeWhere((id) => !activeNotificationIds.contains(id));
  }

  static bool get isInitialized => _isInitialized;
}