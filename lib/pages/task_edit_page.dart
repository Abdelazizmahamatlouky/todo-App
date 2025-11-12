// pages/task_edit_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../models/priority.dart';
import '../providers/task_provider.dart';
import '../services/database_service.dart';

class TaskEditPage extends StatefulWidget {
  final Task? task;

  const TaskEditPage({Key? key, this.task}) : super(key: key);

  @override
  _TaskEditPageState createState() => _TaskEditPageState();
}

class _TaskEditPageState extends State<TaskEditPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final _formKey = GlobalKey<FormState>();

  late String _title;
  late String _description;
  late Category _category;
  late Priority _priority;
  late DateTime _dueDate;
  late TimeOfDay _dueTime;
  late bool _isCompleted;
  late bool _hasReminder;

  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );
    _animationController.forward();

    _loadCategories();
    _initializeForm();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadCategories() async {
    final categories = await DatabaseService.getCategories();
    setState(() {
      _categories = categories;
    });
  }

  void _initializeForm() {
    if (widget.task != null) {
      _title = widget.task!.title;
      _description = widget.task!.description;
      _category = widget.task!.category;
      _priority = widget.task!.priority;
      _dueDate = widget.task!.dueDate;
      _dueTime = TimeOfDay.fromDateTime(widget.task!.dueDate);
      _isCompleted = widget.task!.isCompleted;
      _hasReminder = widget.task!.hasReminder;
    } else {
      _title = '';
      _description = '';
      _category = Category.defaultCategories.first;
      _priority = Priority.medium;
      final now = DateTime.now();
      _dueDate = DateTime(now.year, now.month, now.day + 1); // Demain par défaut
      _dueTime = const TimeOfDay(hour: 9, minute: 0); // 9h00 par défaut
      _isCompleted = false;
      _hasReminder = true; // Rappel activé par défaut
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task != null ? 'Modifier la tâche' : 'Nouvelle tâche'),
        backgroundColor: const Color(0xFF42A5F5),
        foregroundColor: Colors.white,
        actions: [
          if (widget.task != null)
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: _deleteTask,
            ),
        ],
      ),
      body: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, 1),
          end: Offset(0, 0),
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOut,
        )),
        child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: ListView(
              children: [
                _buildInfoMessage(),
                SizedBox(height: 16),
                _buildTitleField(),
                SizedBox(height: 16),
                _buildDescriptionField(),
                SizedBox(height: 16),
                _buildCategoryDropdown(),
                SizedBox(height: 16),
                _buildPrioritySelector(),
                SizedBox(height: 16),
                _buildDatePicker(),
                SizedBox(height: 16),
                _buildTimePicker(),
                SizedBox(height: 16),
                _buildReminderSwitch(),
                SizedBox(height: 16),
                _buildCompletionSwitch(),
                SizedBox(height: 32),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoMessage() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF42A5F5).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF42A5F5).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: const Color(0xFF42A5F5),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Conseil',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF42A5F5),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Ajoutez une tâche avec titre, description, date et heure d\'échéance et catégorie. '
                'Assurez-vous que la date et l\'heure sont précises pour mieux organiser votre journée.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      initialValue: _title,
      decoration: InputDecoration(
        labelText: 'Titre *',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        prefixIcon: Icon(Icons.title, color: const Color(0xFF42A5F5)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF42A5F5)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez saisir un titre';
        }
        return null;
      },
      onSaved: (value) => _title = value!,
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      initialValue: _description,
      decoration: InputDecoration(
        labelText: 'Description',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        prefixIcon: Icon(Icons.description, color: const Color(0xFF42A5F5)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF42A5F5)),
        ),
      ),
      maxLines: 3,
      onSaved: (value) => _description = value ?? '',
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<Category>(
      value: _category,
      decoration: InputDecoration(
        labelText: 'Catégorie',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        prefixIcon: Icon(Icons.category, color: const Color(0xFF42A5F5)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF42A5F5)),
        ),
      ),
      items: _categories.map((category) {
        return DropdownMenuItem<Category>(
          value: category,
          child: Row(
            children: [
              Text(category.icon),
              SizedBox(width: 12),
              Text(category.name),
            ],
          ),
        );
      }).toList(),
      onChanged: (category) {
        if (category != null) {
          setState(() {
            _category = category;
          });
        }
      },
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priorité *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: Priority.values.map((priority) {
            final isSelected = _priority == priority;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Card(
                  elevation: isSelected ? 2 : 0,
                  color: isSelected ? _getPriorityColor(priority) : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: isSelected ? _getPriorityColor(priority) : Colors.grey[300]!,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      setState(() {
                        _priority = priority;
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        priority.displayName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.grey[700],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date d\'échéance *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        ListTile(
          leading: Icon(Icons.calendar_today, color: const Color(0xFF42A5F5)),
          title: Text(
            '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
            style: TextStyle(fontSize: 16),
          ),
          trailing: Icon(Icons.arrow_drop_down, color: const Color(0xFF42A5F5)),
          onTap: () => _selectDate(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey[300]!),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Heure d\'échéance *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        ListTile(
          leading: Icon(Icons.access_time, color: const Color(0xFF42A5F5)),
          title: Text(
            '${_dueTime.hour.toString().padLeft(2, '0')}:${_dueTime.minute.toString().padLeft(2, '0')}',
            style: TextStyle(fontSize: 16),
          ),
          trailing: Icon(Icons.arrow_drop_down, color: const Color(0xFF42A5F5)),
          onTap: () => _selectTime(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey[300]!),
          ),
        ),
      ],
    );
  }

  Widget _buildReminderSwitch() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        title: Text(
          'Activer les rappels',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Recevoir des notifications 30 min, 1h et 1 jour avant l\'échéance',
          style: TextStyle(fontSize: 12),
        ),
        value: _hasReminder,
        onChanged: (value) {
          setState(() {
            _hasReminder = value;
          });
        },
        secondary: Icon(
          Icons.notifications_active,
          color: _hasReminder ? const Color(0xFF42A5F5) : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildCompletionSwitch() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        title: Text(
          'Tâche terminée',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Marquer cette tâche comme complétée',
          style: TextStyle(fontSize: 12),
        ),
        value: _isCompleted,
        onChanged: (value) {
          setState(() {
            _isCompleted = value;
          });
        },
        secondary: Icon(
          _isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: _isCompleted ? const Color(0xFF34C759) : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveTask,
            child: Text('Enregistrer'),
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF42A5F5),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }



  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF42A5F5),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dueTime) {
      setState(() {
        _dueTime = picked;
      });
    }
  }


  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Combiner date et heure avec le fuseau horaire local
      final combinedDateTime = DateTime(
        _dueDate.year,
        _dueDate.month,
        _dueDate.day,
        _dueTime.hour,
        _dueTime.minute,
      );

      // S'assurer que la date est dans le futur
      if (combinedDateTime.isBefore(DateTime.now())) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('La date d\'échéance doit être dans le futur'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final task = Task(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _title,
        description: _description,
        category: _category,
        priority: _priority,
        dueDate: combinedDateTime,
        isCompleted: _isCompleted,
        createdAt: widget.task?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        hasReminder: _hasReminder,
      );

      if (widget.task != null) {
        await taskProvider.updateTask(task);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tâche mise à jour avec succès! ✅'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        await taskProvider.addTask(task);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tâche créée avec succès! ✅'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.pop(context);
    }
  }

  void _deleteTask() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer la tâche'),
        content: Text('Êtes-vous sûr de vouloir supprimer cette tâche ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              final taskProvider = Provider.of<TaskProvider>(context, listen: false);
              taskProvider.deleteTask(widget.task!.id);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}