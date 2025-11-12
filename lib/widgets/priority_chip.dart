import 'package:flutter/material.dart';
import '../models/priority.dart';

class PriorityChip extends StatelessWidget {
  final Priority priority;

  const PriorityChip({Key? key, required this.priority}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        priority.displayName,
        style: TextStyle(
          fontSize: 12,
          color: _getTextColor(priority),
        ),
      ),
      backgroundColor: _getBackgroundColor(priority),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Color _getBackgroundColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return Colors.red.withOpacity(0.2);
      case Priority.medium:
        return Colors.orange.withOpacity(0.2);
      case Priority.low:
        return Colors.green.withOpacity(0.2);
    }
  }

  Color _getTextColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return Colors.red;
      case Priority.medium:
        return Colors.orange;
      case Priority.low:
        return Colors.green;
    }
  }
}