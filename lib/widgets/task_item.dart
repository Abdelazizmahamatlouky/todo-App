// widgets/task_item.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import 'animated_checkbox.dart';
import 'priority_chip.dart';
import 'category_chip.dart';

class TaskItem extends StatefulWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onView;

  const TaskItem({
    Key? key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onView,
  }) : super(key: key);

  @override
  _TaskItemState createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isSwiping = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isSmallScreen = mediaQuery.size.width < 400;

    return GestureDetector(
      onTap: widget.onView,
      child: Dismissible(
        key: Key(widget.task.id),
        direction: DismissDirection.endToStart,
        background: _buildSwipeBackground(),
        onDismissed: (direction) => widget.onDelete(),
        confirmDismiss: (direction) async {
          return await _showDeleteConfirmation();
        },
        child: Card(
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedCheckbox(
                  isCompleted: widget.task.isCompleted,
                  onToggle: widget.onToggle,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre avec gestion du débordement
                      Text(
                        widget.task.title,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 14 : 16,
                          fontWeight: FontWeight.w500,
                          decoration: widget.task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: widget.task.isCompleted
                              ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Description conditionnelle
                      if (widget.task.description.isNotEmpty) ...[
                        SizedBox(height: 4),
                        Text(
                          widget.task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 12 : 14,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            decoration: widget.task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ],
                      SizedBox(height: 8),
                      // CORRECTION : Layout adaptatif pour les chips et la date
                      _buildTaskMetaInfo(context, isSmallScreen),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskMetaInfo(BuildContext context, bool isSmallScreen) {
    if (isSmallScreen) {
      // Layout vertical pour les petits écrans
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PriorityChip(priority: widget.task.priority),
              CategoryChip(category: widget.task.category),
            ],
          ),
          SizedBox(height: 8),
          _buildDueDateText(context),
        ],
      );
    } else {
      // Layout horizontal pour les écrans plus larges
      return Row(
        children: [
          PriorityChip(priority: widget.task.priority),
          SizedBox(width: 8),
          CategoryChip(category: widget.task.category),
          Spacer(),
          _buildDueDateText(context),
        ],
      );
    }
  }

  Widget _buildDueDateText(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(widget.task.dueDate.year, widget.task.dueDate.month, widget.task.dueDate.day);

    String dateText;
    Color? dateColor;

    if (taskDate.isBefore(today) && !widget.task.isCompleted) {
      dateText = 'En retard';
      dateColor = Theme.of(context).colorScheme.error;
    } else if (taskDate == today) {
      dateText = "Aujourd'hui";
      dateColor = Theme.of(context).colorScheme.primary;
    } else if (taskDate == today.add(Duration(days: 1))) {
      dateText = 'Demain';
      dateColor = Theme.of(context).colorScheme.primary.withOpacity(0.8);
    } else {
      dateText = '${widget.task.dueDate.day}/${widget.task.dueDate.month}/${widget.task.dueDate.year}';
      dateColor = Theme.of(context).colorScheme.onSurface.withOpacity(0.6);
    }

    return Text(
      dateText,
      style: TextStyle(
        fontSize: MediaQuery.of(context).size.width < 400 ? 11 : 12,
        color: dateColor,
        fontWeight: taskDate.isBefore(today) && !widget.task.isCompleted
            ? FontWeight.bold
            : FontWeight.normal,
      ),
    );
  }

  Widget _buildSwipeBackground() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.only(right: 20),
          child: Icon(
            Icons.delete,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Supprimer la tâche',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${widget.task.title}" ?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Annuler',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Supprimer',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ) ?? false;
  }
}