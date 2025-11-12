// pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/filter_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/task_item.dart';
import '../widgets/filter_chips.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/task_status_filter.dart';
import 'task_edit_page.dart';
import 'task_detail_page.dart';
import 'dashboard_page.dart';
import 'filter_page.dart';
import '../models/task.dart';
import '../models/priority.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _currentIndex = 0;
  bool _isRefreshing = false;
  String _searchQuery = '';
  TaskStatus _selectedStatus = TaskStatus.all;
  ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.loadTasks();

    setState(() {
      _isRefreshing = false;
    });
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            if (_currentIndex == 0) ..._buildHomeContent(),
            if (_currentIndex == 1) Expanded(child: DashboardPage()),
          ],
        ),
      ),
      floatingActionButton: _currentIndex == 0 ? _buildFloatingActionButton() : null,
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  List<Widget> _buildHomeContent() {
    return [
      _buildSearchSection(),
      _buildStatusFilter(),
      _buildStatsOverview(),
      FilterChips(),
      SizedBox(height: 8),
      Expanded(child: _buildTaskList()),
    ];
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentIndex == 0 ? 'Mes Tâches' : 'Tableau de Bord',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF42A5F5),
                      fontFamily: 'Roboto',
                    ),
                  ),
                  SizedBox(height: 4),
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      final stats = _calculateStatistics(taskProvider);
                      return Text(
                        '${stats['completed']} terminées • ${stats['pending']} en cours • ${stats['urgent']} urgentes',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ],
              ),
            ),
            _buildAppBarActions(),
          ],
        ),
      ),
    );
  }

  Map<String, int> _calculateStatistics(TaskProvider taskProvider) {
    final tasks = taskProvider.tasks;
    final completed = tasks.where((task) => task.isCompleted).length;
    final pending = tasks.where((task) => !task.isCompleted).length;

    final now = DateTime.now();
    final tomorrow = now.add(Duration(days: 1));
    final urgent = tasks.where((task) {
      if (task.isCompleted) return false;
      final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      final isTodayOrTomorrow = taskDate == DateTime(now.year, now.month, now.day) ||
          taskDate == DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      final isHighPriority = task.priority == Priority.high;
      return isTodayOrTomorrow && isHighPriority;
    }).length;

    return {
      'completed': completed,
      'pending': pending,
      'urgent': urgent,
      'total': tasks.length,
    };
  }

  Widget _buildAppBarActions() {
    return Row(
      children: [
        _buildActionButton(
          icon: Icons.refresh_rounded,
          onPressed: _refreshData,
          isLoading: _isRefreshing,
        ),
        SizedBox(width: 8),
        _buildThemeToggle(),
        SizedBox(width: 8),
        _buildActionButton(
          icon: Icons.filter_list_rounded,
          onPressed: () => _showFilterPage(context),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF42A5F5).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        iconSize: 20,
        padding: EdgeInsets.zero,
        icon: isLoading
            ? SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF42A5F5)),
          ),
        )
            : Icon(icon, color: const Color(0xFF42A5F5)),
        onPressed: isLoading ? null : onPressed,
      ),
    );
  }

  Widget _buildThemeToggle() {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF42A5F5).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            iconSize: 20,
            padding: EdgeInsets.zero,
            icon: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: themeProvider.isDarkMode
                  ? Icon(Icons.light_mode_rounded, key: ValueKey('light'), color: const Color(0xFF42A5F5))
                  : Icon(Icons.dark_mode_rounded, key: ValueKey('dark'), color: const Color(0xFF42A5F5)),
            ),
            onPressed: () {
              themeProvider.toggleTheme(!themeProvider.isDarkMode);
            },
          ),
        );
      },
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SearchBarWidget(
        controller: _searchController,
        onSearchChanged: (query) {
          setState(() {
            _searchQuery = query;
          });
        },
        onClear: _clearSearch,
      ),
    );
  }

  Widget _buildStatusFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TaskStatusFilter(
        selectedStatus: _selectedStatus,
        onStatusChanged: (status) {
          setState(() {
            _selectedStatus = status;
          });
        },
      ),
    );
  }

  Widget _buildStatsOverview() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final stats = _calculateStatistics(taskProvider);

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                value: stats['total'].toString(),
                label: 'Total',
                color: const Color(0xFF42A5F5),
              ),
              _buildStatItem(
                value: stats['completed'].toString(),
                label: 'Terminé',
                color: const Color(0xFF34C759),
              ),
              _buildStatItem(
                value: stats['urgent'].toString(),
                label: 'Urgent',
                color: const Color(0xFFFF3B30),
              ),
              _buildStatItem(
                value: stats['pending'].toString(),
                label: 'En cours',
                color: const Color(0xFFFF9500),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem({required String value, required String label, required Color color}) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        if (taskProvider.isLoading && taskProvider.tasks.isEmpty) {
          return _buildLoadingState();
        }

        final tasks = _getFilteredAndSortedTasks(taskProvider);

        if (tasks.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          backgroundColor: Theme.of(context).colorScheme.background,
          color: const Color(0xFF42A5F5),
          onRefresh: _refreshData,
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.all(16),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return AnimatedTaskItem(
                key: Key('${task.id}-${task.updatedAt.millisecondsSinceEpoch}'),
                task: task,
                animationController: _animationController,
                index: index,
                onToggle: () => _toggleTaskCompletion(taskProvider, task),
                onEdit: () => _editTask(context, task),
                onView: () => _viewTaskDetails(context, task),
                onDelete: () => _deleteTask(taskProvider, task),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF42A5F5)),
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Chargement des tâches...',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.5,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.task_alt_rounded,
                  size: 80,
                  color: const Color(0xFF42A5F5).withOpacity(0.3),
                ),
                SizedBox(height: 20),
                Text(
                  _searchQuery.isNotEmpty || _selectedStatus != TaskStatus.all
                      ? 'Aucune tâche ne correspond aux critères'
                      : 'Aucune tâche trouvée',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    _searchQuery.isNotEmpty
                        ? 'Essayez de modifier votre recherche ou vos filtres'
                        : 'Commencez par ajouter votre première tâche',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                if (_searchQuery.isNotEmpty || _selectedStatus != TaskStatus.all)
                  ElevatedButton(
                    onPressed: _clearFilters,
                    child: Text('Réinitialiser les filtres'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5),
                      foregroundColor: Colors.white,
                    ),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: () => _addNewTask(context),
                    icon: Icon(Icons.add_rounded),
                    label: Text('Nouvelle Tâche'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = TaskStatus.all;
      _searchController.clear();
    });
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    filterProvider.clearAllFilters();
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () => _addNewTask(context),
      backgroundColor: const Color(0xFF42A5F5),
      foregroundColor: Colors.white,
      elevation: 4,
      child: Icon(Icons.add_rounded, size: 28),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Theme.of(context).colorScheme.surface,
          selectedItemColor: const Color(0xFF42A5F5),
          unselectedItemColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_rounded),
              activeIcon: Icon(Icons.list_alt_rounded),
              label: 'Tâches',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
          ],
        ),
      ),
    );
  }

  List<Task> _getFilteredAndSortedTasks(TaskProvider taskProvider) {
    List<Task> tasks = taskProvider.tasks;

    // Appliquer la recherche
    if (_searchQuery.isNotEmpty) {
      tasks = _performSearch(tasks, _searchQuery);
    }

    // Appliquer le filtre de statut
    tasks = _applyStatusFilter(tasks);

    // Appliquer les filtres du provider
    final filterProvider = Provider.of<FilterProvider>(context);
    tasks = _applyProviderFilters(tasks, filterProvider);

    // Trier par priorité et date
    return _sortTasks(tasks);
  }

  List<Task> _performSearch(List<Task> tasks, String query) {
    final lowercaseQuery = query.toLowerCase();
    return tasks.where((task) {
      return task.title.toLowerCase().contains(lowercaseQuery) ||
          task.description.toLowerCase().contains(lowercaseQuery) ||
          task.category.name.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  List<Task> _applyStatusFilter(List<Task> tasks) {
    switch (_selectedStatus) {
      case TaskStatus.completed:
        return tasks.where((task) => task.isCompleted).toList();
      case TaskStatus.pending:
        return tasks.where((task) => !task.isCompleted).toList();
      case TaskStatus.overdue:
        final now = DateTime.now();
        return tasks.where((task) =>
        !task.isCompleted &&
            task.dueDate.isBefore(DateTime(now.year, now.month, now.day))
        ).toList();
      case TaskStatus.urgent:
        final now = DateTime.now();
        final tomorrow = now.add(Duration(days: 1));
        return tasks.where((task) {
          if (task.isCompleted) return false;
          final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
          final isTodayOrTomorrow = taskDate == DateTime(now.year, now.month, now.day) ||
              taskDate == DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
          final isHighPriority = task.priority == Priority.high;
          return isTodayOrTomorrow && isHighPriority;
        }).toList();
      case TaskStatus.all:
      default:
        return tasks;
    }
  }

  List<Task> _applyProviderFilters(List<Task> tasks, FilterProvider filterProvider) {
    // Filtrer par catégorie
    if (filterProvider.selectedCategories.isNotEmpty) {
      tasks = tasks.where((task) =>
          filterProvider.selectedCategories.contains(task.category.id)
      ).toList();
    }

    // Filtrer par priorité
    if (filterProvider.selectedPriorities.isNotEmpty) {
      tasks = tasks.where((task) =>
          filterProvider.selectedPriorities.contains(task.priority)
      ).toList();
    }

    // Filtrer par date
    if (filterProvider.selectedDate != null) {
      final selectedDate = filterProvider.selectedDate!;
      tasks = tasks.where((task) =>
      task.dueDate.year == selectedDate.year &&
          task.dueDate.month == selectedDate.month &&
          task.dueDate.day == selectedDate.day
      ).toList();
    }

    // Filtrer par état de complétion
    if (filterProvider.isCompleted != null) {
      tasks = tasks.where((task) =>
      task.isCompleted == filterProvider.isCompleted
      ).toList();
    }

    return tasks;
  }

  List<Task> _sortTasks(List<Task> tasks) {
    tasks.sort((a, b) {
      // Trier par priorité (haute d'abord)
      if (a.priority.value != b.priority.value) {
        return b.priority.value.compareTo(a.priority.value);
      }
      // Trier par date (plus proche d'abord)
      return a.dueDate.compareTo(b.dueDate);
    });
    return tasks;
  }

  void _addNewTask(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskEditPage()),
    );
  }

  void _editTask(BuildContext context, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskEditPage(task: task)),
    );
  }

  void _viewTaskDetails(BuildContext context, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskDetailPage(task: task)),
    );
  }

  void _toggleTaskCompletion(TaskProvider taskProvider, Task task) {
    taskProvider.toggleTaskCompletion(task.id);
  }

  void _deleteTask(TaskProvider taskProvider, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Supprimer la tâche'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${task.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              taskProvider.deleteTask(task.id);
              Navigator.pop(context);
            },
            child: Text(
              'Supprimer',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FilterPage()),
    );
  }
}

class AnimatedTaskItem extends StatelessWidget {
  final Task task;
  final AnimationController animationController;
  final int index;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onView;
  final VoidCallback onDelete;

  const AnimatedTaskItem({
    Key? key,
    required this.task,
    required this.animationController,
    required this.index,
    required this.onToggle,
    required this.onEdit,
    required this.onView,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent: animationController,
      curve: Interval(
        (index / 15) * 0.5,
        1.0,
        curve: Curves.easeOut,
      ),
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset(0.5, 0.0),
        end: Offset(0, 0),
      ).animate(animation),
      child: FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: 0.9,
            end: 1.0,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          )),
          child: TaskItem(
            task: task,
            onToggle: onToggle,
            onEdit: onEdit,
            onView: onView,
            onDelete: onDelete,
          ),
        ),
      ),
    );
  }
}