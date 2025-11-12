// widgets/task_status_filter.dart
import 'package:flutter/material.dart';

enum TaskStatus {
  all,
  completed,
  pending,
  overdue,
  urgent,
}

class TaskStatusFilter extends StatelessWidget {
  final TaskStatus selectedStatus;
  final ValueChanged<TaskStatus> onStatusChanged;

  const TaskStatusFilter({
    Key? key,
    required this.selectedStatus,
    required this.onStatusChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: TaskStatus.values.map((status) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                _getStatusText(status),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selectedStatus == status ? FontWeight.bold : FontWeight.normal,
                  color: selectedStatus == status ? Colors.white : null,
                ),
              ),
              selected: selectedStatus == status,
              onSelected: (selected) => onStatusChanged(status),
              backgroundColor: Theme.of(context).colorScheme.surface,
              selectedColor: _getStatusColor(status),
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _getStatusText(TaskStatus status) {
    switch (status) {
      case TaskStatus.all:
        return 'Toutes';
      case TaskStatus.completed:
        return 'Terminées';
      case TaskStatus.pending:
        return 'En cours';
      case TaskStatus.overdue:
        return 'En retard';
      case TaskStatus.urgent:
        return 'Urgentes';
    }
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.all:
        return const Color(0xFF42A5F5);
      case TaskStatus.completed:
        return const Color(0xFF34C759);
      case TaskStatus.pending:
        return const Color(0xFFFF9500);
      case TaskStatus.overdue:
        return const Color(0xFFFF3B30);
      case TaskStatus.urgent:
        return const Color(0xFFFF2D55);
    }
  }
}