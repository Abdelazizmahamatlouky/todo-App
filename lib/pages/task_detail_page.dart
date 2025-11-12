// pages/task_detail_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../models/priority.dart';
import '../providers/task_provider.dart';
import 'task_edit_page.dart';

class TaskDetailPage extends StatelessWidget {
  final Task task;

  const TaskDetailPage({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Détails de la tâche'),
        backgroundColor: const Color(0xFF42A5F5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.edit_rounded),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => TaskEditPage(task: task),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            SizedBox(height: 24),
            _buildTaskInfo(),
            SizedBox(height: 24),
            _buildDescription(),
            Spacer(),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: _getPriorityColor(task.priority).withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: _getPriorityColor(task.priority),
              width: 2,
            ),
          ),
          child: Icon(
            task.isCompleted ? Icons.check_rounded : Icons.access_time_rounded,
            color: _getPriorityColor(task.priority),
            size: 30,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4),
              Text(
                task.isCompleted ? 'Terminée' : 'En cours',
                style: TextStyle(
                  fontSize: 16,
                  color: task.isCompleted ? const Color(0xFF34C759) : const Color(0xFFFF9500),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskInfo() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildInfoRowWithIcon('Catégorie', task.category.name, Icons.category_rounded),
          SizedBox(height: 12),
          _buildInfoRowWithIcon('Priorité', task.priority.displayName, _getPriorityIconData(task.priority)),
          SizedBox(height: 12),
          _buildInfoRowWithIcon(
            'Échéance',
            _formatDateTime(task.dueDate),
            Icons.calendar_today_rounded,
          ),
          SizedBox(height: 12),
          _buildInfoRowWithIcon(
            'Rappel',
            task.hasReminder ? 'Activé' : 'Désactivé',
            Icons.notifications_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowWithIcon(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFF42A5F5).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(icon, size: 16, color: const Color(0xFF42A5F5)),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    if (task.description.isEmpty) {
      return Container();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            task.description,
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              taskProvider.toggleTaskCompletion(task.id);
              Navigator.pop(context);
            },
            child: Text(task.isCompleted ? 'Marquer en cours' : 'Marquer terminée'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => TaskEditPage(task: task),
                ),
              );
            },
            child: Text('Modifier'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF42A5F5),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return const Color(0xFFFF3B30);
      case Priority.medium:
        return const Color(0xFFFF9500);
      case Priority.low:
        return const Color(0xFF34C759);
    }
  }

  IconData _getPriorityIconData(Priority priority) {
    switch (priority) {
      case Priority.high:
        return Icons.warning_amber_rounded;
      case Priority.medium:
        return Icons.info_outline_rounded;
      case Priority.low:
        return Icons.check_circle_outline_rounded;
    }
  }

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
}