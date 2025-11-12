// pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../models/priority.dart';
import '../models/category.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > 768;
            final isLargeTablet = constraints.maxWidth > 1024;
            final padding = isLargeTablet ? 32.0 : isTablet ? 24.0 : 16.0;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: _buildHeader(context, isTablet, padding),
                ),

                // Section Statistiques
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: padding),
                    child: _buildStatsSection(taskProvider, constraints),
                  ),
                ),

                // Section Analytics
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: _buildAnalyticsSection(taskProvider, constraints),
                  ),
                ),

                // Section Tâches
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: _buildTasksSection(taskProvider, constraints),
                  ),
                ),

                // Espace en bas
                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isTablet, double padding) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF42A5F5).withOpacity(0.1),
            const Color(0xFF42A5F5).withOpacity(0.05),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'Tableau de Bord',
                style: TextStyle(
                  fontSize: isTablet ? 32.0 : 28.0,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF42A5F5),
                  fontFamily: 'Roboto',
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Consumer<TaskProvider>(
                builder: (context, taskProvider, child) {
                  final stats = _getSimpleStats(taskProvider);
                  return Text(
                    '${stats['completed']} tâches terminées • ${stats['pending']} en cours',
                    style: TextStyle(
                      fontSize: isTablet ? 18.0 : 16.0,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, int> _getSimpleStats(TaskProvider taskProvider) {
    return {
      'completed': taskProvider.completedTasksCount,
      'pending': taskProvider.pendingTasksCount,
    };
  }

  Widget _buildStatsSection(TaskProvider taskProvider, BoxConstraints constraints) {
    final isTablet = constraints.maxWidth > 768;
    final isLargeTablet = constraints.maxWidth > 1024;
    final crossAxisCount = isLargeTablet ? 3 : isTablet ? 2 : 2;

    final stats = _getMainStats(taskProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          title: 'Aperçu Global',
          icon: Icons.analytics_rounded,
          isTablet: isTablet,
        ),
        const SizedBox(height: 16),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: isTablet ? 16.0 : 12.0,
            mainAxisSpacing: isTablet ? 16.0 : 12.0,
            childAspectRatio: _getStatsAspectRatio(constraints),
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            return _AnimatedStatCard(
              data: stats[index],
              animation: _fadeAnimation,
              delay: index * 150,
              constraints: constraints,
            );
          },
        ),
      ],
    );
  }

  double _getStatsAspectRatio(BoxConstraints constraints) {
    if (constraints.maxWidth > 1024) return 1.8;
    if (constraints.maxWidth > 768) return 1.6;
    if (constraints.maxWidth > 400) return 1.4;
    return 1.2;
  }

  List<_StatData> _getMainStats(TaskProvider taskProvider) {
    final todayTasks = taskProvider.getTodayTasks();
    final upcomingTasks = taskProvider.getUpcomingTasks();

    return [
      _StatData(
        title: 'Total',
        value: taskProvider.totalTasksCount,
        subtitle: 'Toutes les tâches',
        color: const Color(0xFF42A5F5),
        icon: Icons.list_alt_rounded,
        gradient: const [Color(0xFF42A5F5), Color(0xFF1976D2)],
      ),
      _StatData(
        title: 'Terminées',
        value: taskProvider.completedTasksCount,
        subtitle: 'Tâches accomplies',
        color: const Color(0xFF34C759),
        icon: Icons.check_circle_rounded,
        gradient: const [Color(0xFF34C759), Color(0xFF2E7D32)],
      ),
      _StatData(
        title: 'En Cours',
        value: taskProvider.pendingTasksCount,
        subtitle: 'À compléter',
        color: const Color(0xFFFF9500),
        icon: Icons.access_time_rounded,
        gradient: const [Color(0xFFFF9500), Color(0xFFEF6C00)],
      ),
      _StatData(
        title: "Aujourd'hui",
        value: todayTasks.length,
        subtitle: 'Échéances du jour',
        color: const Color(0xFFAF52DE),
        icon: Icons.today_rounded,
        gradient: const [Color(0xFFAF52DE), Color(0xFF7B1FA2)],
      ),
      _StatData(
        title: 'À Venir',
        value: upcomingTasks.length,
        subtitle: '7 prochains jours',
        color: const Color(0xFFFF3B30),
        icon: Icons.upcoming_rounded,
        gradient: const [Color(0xFFFF3B30), Color(0xFFC62828)],
      ),
      _StatData(
        title: 'En Retard',
        value: taskProvider.overdueTasksCount,
        subtitle: 'Attention requise',
        color: const Color(0xFFFF6B35),
        icon: Icons.warning_rounded,
        gradient: const [Color(0xFFFF6B35), Color(0xFFE65100)],
      ),
    ];
  }

  Widget _buildAnalyticsSection(TaskProvider taskProvider, BoxConstraints constraints) {
    final isTablet = constraints.maxWidth > 768;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          title: 'Analyses Détaillées',
          icon: Icons.insights_rounded,
          isTablet: isTablet,
        ),
        const SizedBox(height: 16),

        if (isTablet)
          _buildTabletAnalytics(taskProvider, constraints)
        else
          _buildMobileAnalytics(taskProvider, constraints),
      ],
    );
  }

  Widget _buildTabletAnalytics(TaskProvider taskProvider, BoxConstraints constraints) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: _buildPriorityChart(context, taskProvider, true),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: _buildCategoryDistribution(taskProvider, true),
        ),
      ],
    );
  }

  Widget _buildMobileAnalytics(TaskProvider taskProvider, BoxConstraints constraints) {
    return Column(
      children: [
        _buildPriorityChart(context, taskProvider, false),
        const SizedBox(height: 16),
        _buildCategoryDistribution(taskProvider, false),
      ],
    );
  }

  Widget _buildPriorityChart(BuildContext context, TaskProvider taskProvider, bool isTablet) {
    return _AnimatedChartCard(
      title: 'Répartition par Priorité',
      icon: Icons.bar_chart_rounded,
      animation: _fadeAnimation,
      delay: 200,
      isTablet: isTablet,
      child: Column(
        children: Priority.values.map((priority) {
          final tasks = taskProvider.getTasksByPriority(priority);
          final total = taskProvider.totalTasksCount;
          final percentage = total > 0 ? (tasks.length / total * 100.0) : 0.0;

          return _AnimatedPriorityBar(
            priority: priority,
            count: tasks.length,
            percentage: percentage,
            color: _getPriorityColor(priority),
            animation: _fadeAnimation,
            delay: Priority.values.indexOf(priority) * 100,
            isTablet: isTablet,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryDistribution(TaskProvider taskProvider, bool isTablet) {
    final categories = taskProvider.tasks
        .groupListsBy((task) => task.category.id)
        .entries
        .map((entry) {
      final category = entry.value.first.category;
      final count = entry.value.length;
      final percentage = taskProvider.totalTasksCount > 0
          ? (count / taskProvider.totalTasksCount * 100.0)
          : 0.0;

      return _CategoryData(
        category: category,
        count: count,
        percentage: percentage,
      );
    }).toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return _AnimatedChartCard(
      title: 'Par Catégorie',
      icon: Icons.category_rounded,
      animation: _fadeAnimation,
      delay: 300,
      isTablet: isTablet,
      child: Column(
        children: categories.take(4).map((categoryData) {
          return _AnimatedCategoryBar(
            categoryData: categoryData,
            animation: _fadeAnimation,
            delay: categories.indexOf(categoryData) * 80,
            isTablet: isTablet,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTasksSection(TaskProvider taskProvider, BoxConstraints constraints) {
    final isTablet = constraints.maxWidth > 768;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          title: 'Tâches Importantes',
          icon: Icons.task_rounded,
          isTablet: isTablet,
        ),
        const SizedBox(height: 16),

        if (isTablet)
          _buildTabletTasks(taskProvider, constraints)
        else
          _buildMobileTasks(taskProvider, constraints),
      ],
    );
  }

  Widget _buildTabletTasks(TaskProvider taskProvider, BoxConstraints constraints) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildRecentTasks(context, taskProvider, true),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildUrgentTasks(taskProvider, true),
        ),
      ],
    );
  }

  Widget _buildMobileTasks(TaskProvider taskProvider, BoxConstraints constraints) {
    return Column(
      children: [
        _buildRecentTasks(context, taskProvider, false),
        const SizedBox(height: 16),
        _buildUrgentTasks(taskProvider, false),
      ],
    );
  }

  Widget _buildRecentTasks(BuildContext context, TaskProvider taskProvider, bool isTablet) {
    final recentTasks = taskProvider.getRecentTasks(limit: 4);

    return _AnimatedTasksCard(
      title: 'Tâches Récentes',
      icon: Icons.update_rounded,
      animation: _fadeAnimation,
      delay: 400,
      isTablet: isTablet,
      isEmpty: recentTasks.isEmpty,
      emptyMessage: 'Aucune tâche récente',
      emptyDescription: 'Les nouvelles tâches apparaîtront ici',
      child: Column(
        children: recentTasks
            .asMap()
            .entries
            .map((entry) => _AnimatedTaskItem(
          task: entry.value,
          animation: _fadeAnimation,
          delay: entry.key * 100,
          isTablet: isTablet,
          showCategory: true,
        ))
            .toList(),
      ),
    );
  }

  Widget _buildUrgentTasks(TaskProvider taskProvider, bool isTablet) {
    final urgentTasks = taskProvider.tasks
        .where((task) =>
    task.priority == Priority.high &&
        !task.isCompleted &&
        task.dueDate.isAfter(DateTime.now()))
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final displayTasks = urgentTasks.take(4).toList();

    return _AnimatedTasksCard(
      title: 'Tâches Urgentes',
      icon: Icons.priority_high_rounded,
      animation: _fadeAnimation,
      delay: 500,
      isTablet: isTablet,
      isEmpty: displayTasks.isEmpty,
      emptyMessage: 'Aucune tâche urgente',
      emptyDescription: 'Les tâches prioritaires apparaîtront ici',
      child: Column(
        children: displayTasks
            .asMap()
            .entries
            .map((entry) => _AnimatedTaskItem(
          task: entry.value,
          animation: _fadeAnimation,
          delay: entry.key * 100,
          isTablet: isTablet,
          showPriority: true,
        ))
            .toList(),
      ),
    );
  }

  Widget _buildSectionTitle({
    required String title,
    required IconData icon,
    required bool isTablet,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF42A5F5),
          size: isTablet ? 28.0 : 24.0,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 22.0 : 18.0,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  static Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return const Color(0xFFFF3B30);
      case Priority.medium:
        return const Color(0xFFFF9500);
      case Priority.low:
        return const Color(0xFF34C759);
    }
  }
}

// ========== MODÈLES DE DONNÉES ==========

class _StatData {
  final String title;
  final int value;
  final String subtitle;
  final Color color;
  final IconData icon;
  final List<Color> gradient;

  _StatData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.gradient,
  });
}

class _CategoryData {
  final Category category;
  final int count;
  final double percentage;

  _CategoryData({
    required this.category,
    required this.count,
    required this.percentage,
  });
}

// ========== WIDGETS ANIMÉS CORRIGÉS ==========

class _AnimatedStatCard extends StatefulWidget {
  final _StatData data;
  final Animation<double> animation;
  final int delay;
  final BoxConstraints constraints;

  const _AnimatedStatCard({
    required this.data,
    required this.animation,
    required this.delay,
    required this.constraints,
  });

  @override
  State<_AnimatedStatCard> createState() => _AnimatedStatCardState();
}

class _AnimatedStatCardState extends State<_AnimatedStatCard> {
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    final startDelay = widget.delay / 1000;

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: widget.animation,
      curve: Interval(
        _clampDouble(0.1 + startDelay, 0.0, 1.0),
        _clampDouble(0.8 + startDelay, 0.0, 1.0),
        curve: Curves.elasticOut,
      ),
    ));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: widget.animation,
      curve: Interval(
        _clampDouble(0.0 + startDelay, 0.0, 1.0),
        _clampDouble(0.6 + startDelay, 0.0, 1.0),
        curve: Curves.easeIn,
      ),
    ));
  }

  double _clampDouble(double value, double min, double max) {
    return value.clamp(min, max);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = widget.constraints.maxWidth > 768;
    final isSmall = widget.constraints.maxWidth < 350;

    final iconSize = isSmall ? 20.0 : (isTablet ? 28.0 : 24.0);
    final valueFontSize = isSmall ? 20.0 : (isTablet ? 28.0 : 24.0);
    final titleFontSize = isSmall ? 12.0 : (isTablet ? 16.0 : 14.0);
    final subtitleFontSize = isSmall ? 10.0 : (isTablet ? 14.0 : 12.0);
    final padding = isSmall ? 12.0 : (isTablet ? 20.0 : 16.0);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Container(
          constraints: BoxConstraints(
            minHeight: isSmall ? 100 : 120,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.data.gradient,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.data.color.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {},
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icone et valeur
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(isSmall ? 6.0 : 8.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.data.icon,
                            size: iconSize,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.data.value.toString(),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: valueFontSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Titre et sous-titre
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.data.title,
                          style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.data.subtitle,
                          style: TextStyle(
                            fontSize: subtitleFontSize,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedChartCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Animation<double> animation;
  final int delay;
  final bool isTablet;
  final Widget child;

  const _AnimatedChartCard({
    required this.title,
    required this.icon,
    required this.animation,
    required this.delay,
    required this.isTablet,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    double _clampDouble(double value, double min, double max) {
      return value.clamp(min, max);
    }

    final startDelay = delay / 1000;

    final opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.1 + startDelay, 0.0, 1.0),
        _clampDouble(0.8 + startDelay, 0.0, 1.0),
        curve: Curves.easeIn,
      ),
    ));

    final slideAnimation = Tween<Offset>(
      begin: const Offset(0.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.0 + startDelay, 0.0, 1.0),
        _clampDouble(0.6 + startDelay, 0.0, 1.0),
        curve: Curves.easeOut,
      ),
    ));



    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: opacityAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(isTablet ? 20.0 : 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: const Color(0xFF42A5F5),
                      size: isTablet ? 24.0 : 20.0,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: isTablet ? 18.0 : 16.0,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedPriorityBar extends StatelessWidget {
  final Priority priority;
  final int count;
  final double percentage;
  final Color color;
  final Animation<double> animation;
  final int delay;
  final bool isTablet;

  const _AnimatedPriorityBar({
    required this.priority,
    required this.count,
    required this.percentage,
    required this.color,
    required this.animation,
    required this.delay,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {

    double _clampDouble(double value, double min, double max) {
      return value.clamp(min, max);
    }

    final startDelay = delay / 1000;

    final widthAnimation = Tween<double>(
      begin: 0.0,
      end: percentage / 100,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.3 + startDelay, 0.0, 1.0),
        _clampDouble(1.0 + startDelay, 0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
    ));

    final opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.1 + startDelay, 0.0, 1.0),
        _clampDouble(0.8 + startDelay, 0.0, 1.0),
        curve: Curves.easeIn,
      ),
    ));



    final fontSize = isTablet ? 14.0 : 12.0;
    final smallFontSize = isTablet ? 12.0 : 10.0;
    final barHeight = isTablet ? 8.0 : 6.0;
    final iconSize = isTablet ? 14.0 : 12.0;

    return FadeTransition(
      opacity: opacityAnimation,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isTablet ? 8.0 : 6.0),
        child: Row(
          children: [
            // Icône de priorité
            Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),

            // Nom de la priorité
            Expanded(
              flex: 3,
              child: Text(
                priority.displayName,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: fontSize,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Barre de progression
            Expanded(
              flex: 4,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Fond de la barre
                      Container(
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      // Barre de progression animée
                      AnimatedBuilder(
                        animation: widthAnimation,
                        builder: (context, child) {
                          return Container(
                            height: barHeight,
                            width: constraints.maxWidth * widthAnimation.value,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),

            // Pourcentage et compte
            Expanded(
              flex: 2,
              child: AnimatedBuilder(
                animation: opacityAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: opacityAnimation.value,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            '${percentage.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: smallFontSize,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '($count)',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6),
                              fontSize: smallFontSize,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedCategoryBar extends StatelessWidget {
  final _CategoryData categoryData;
  final Animation<double> animation;
  final int delay;
  final bool isTablet;

  const _AnimatedCategoryBar({
    required this.categoryData,
    required this.animation,
    required this.delay,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    double _clampDouble(double value, double min, double max) {
      return value.clamp(min, max);
    }

    final startDelay = delay / 1000;

    final widthAnimation = Tween<double>(
      begin: 0.0,
      end: categoryData.percentage / 100,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.3 + startDelay, 0.0, 1.0),
        _clampDouble(1.0 + startDelay, 0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
    ));

    final opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.1 + startDelay, 0.0, 1.0),
        _clampDouble(0.8 + startDelay, 0.0, 1.0),
        curve: Curves.easeIn,
      ),
    ));



    final color = _getSafeCategoryColor(categoryData.category.color);
    final fontSize = isTablet ? 12.0 : 11.0;
    final smallFontSize = isTablet ? 11.0 : 10.0;
    final barHeight = isTablet ? 6.0 : 5.0;

    return FadeTransition(
      opacity: opacityAnimation,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isTablet ? 6.0 : 5.0),
        child: Row(
          children: [
            // Icône de catégorie
            Text(
              categoryData.category.icon,
              style: TextStyle(fontSize: isTablet ? 14.0 : 12.0),
            ),
            const SizedBox(width: 8),

            // Nom de la catégorie
            Expanded(
              flex: 3,
              child: Text(
                categoryData.category.name,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: fontSize,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Barre de progression
            Expanded(
              flex: 4,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Container(
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: widthAnimation,
                        builder: (context, child) {
                          return Container(
                            height: barHeight,
                            width: constraints.maxWidth * widthAnimation.value,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),

            // Pourcentage
            Expanded(
              flex: 2,
              child: AnimatedBuilder(
                animation: opacityAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: opacityAnimation.value,
                    child: Text(
                      '${categoryData.percentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: smallFontSize,
                      ),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getSafeCategoryColor(String colorString) {
    try {
      return Color(int.parse(colorString));
    } catch (_) {
      return const Color(0xFF42A5F5);
    }
  }
}

class _AnimatedTasksCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Animation<double> animation;
  final int delay;
  final bool isTablet;
  final bool isEmpty;
  final String emptyMessage;
  final String emptyDescription;
  final Widget child;

  const _AnimatedTasksCard({
    required this.title,
    required this.icon,
    required this.animation,
    required this.delay,
    required this.isTablet,
    required this.isEmpty,
    required this.emptyMessage,
    required this.emptyDescription,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    double _clampDouble(double value, double min, double max) {
      return value.clamp(min, max);
    }

    final startDelay = delay / 1000;

    final opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.1 + startDelay, 0.0, 1.0),
        _clampDouble(0.8 + startDelay, 0.0, 1.0),
        curve: Curves.easeIn,
      ),
    ));

    final slideAnimation = Tween<Offset>(
      begin: const Offset(0.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.0 + startDelay, 0.0, 1.0),
        _clampDouble(0.6 + startDelay, 0.0, 1.0),
        curve: Curves.easeOut,
      ),
    ));



    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: opacityAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(isTablet ? 20.0 : 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: const Color(0xFF42A5F5),
                      size: isTablet ? 24.0 : 20.0,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: isTablet ? 18.0 : 16.0,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isEmpty)
                  _buildEmptyState(context, isTablet, emptyMessage, emptyDescription)
                else
                  child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isTablet, String message, String description) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 30.0 : 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_rounded,
            size: isTablet ? 48.0 : 36.0,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: isTablet ? 16.0 : 14.0,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 20.0 : 16.0),
            child: Text(
              description,
              style: TextStyle(
                fontSize: isTablet ? 12.0 : 11.0,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedTaskItem extends StatelessWidget {
  final Task task;
  final Animation<double> animation;
  final int delay;
  final bool isTablet;
  final bool showCategory;
  final bool showPriority;

  const _AnimatedTaskItem({
    required this.task,
    required this.animation,
    required this.delay,
    required this.isTablet,
    this.showCategory = false,
    this.showPriority = false,
  });

  @override
  Widget build(BuildContext context) {
    double _clampDouble(double value, double min, double max) {
      return value.clamp(min, max);
    }

    final startDelay = delay / 1000;

    final opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.2 + startDelay, 0.0, 1.0),
        _clampDouble(0.8 + startDelay, 0.0, 1.0),
        curve: Curves.easeIn,
      ),
    ));

    final slideAnimation = Tween<Offset>(
      begin: const Offset(0.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Interval(
        _clampDouble(0.1 + startDelay, 0.0, 1.0),
        _clampDouble(0.6 + startDelay, 0.0, 1.0),
        curve: Curves.easeOut,
      ),
    ));



    final theme = Theme.of(context);
    final priorityColor = _getPriorityColor(task.priority);

    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: opacityAnimation,
        child: Container(
          margin: EdgeInsets.only(bottom: isTablet ? 12.0 : 8.0),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.1),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {},
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 16.0 : 12.0),
                child: Row(
                  children: [
                    // Avatar avec statut
                    _buildTaskAvatar(priorityColor, isTablet),
                    SizedBox(width: isTablet ? 16.0 : 12.0),

                    // Contenu de la tâche
                    Expanded(
                      child: _buildTaskContent(theme, isTablet),
                    ),

                    // Badges supplémentaires
                    if (showCategory || showPriority)
                      SizedBox(width: isTablet ? 12.0 : 8.0),

                    if (showCategory)
                      _buildCategoryBadge(isTablet),

                    if (showPriority)
                      _buildPriorityBadge(priorityColor, isTablet),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskAvatar(Color priorityColor, bool isTablet) {
    final avatarSize = isTablet ? 44.0 : 36.0;
    final iconSize = isTablet ? 20.0 : 16.0;

    return Container(
      width: avatarSize,
      height: avatarSize,
      decoration: BoxDecoration(
        color: priorityColor.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: priorityColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Icon(
        task.isCompleted ? Icons.check_rounded : Icons.circle_rounded,
        color: priorityColor,
        size: iconSize,
      ),
    );
  }

  Widget _buildTaskContent(ThemeData theme, bool isTablet) {
    final titleFontSize = isTablet ? 16.0 : 14.0;
    final subtitleFontSize = isTablet ? 12.0 : 11.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Titre
        Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted
                ? theme.colorScheme.onSurface.withOpacity(0.5)
                : theme.colorScheme.onSurface,
          ),
        ),

        const SizedBox(height: 4),

        // Date et heure
        Row(
          children: [
            Icon(
              Icons.access_time_rounded,
              size: subtitleFontSize,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                _formatDateTime(task.dueDate),
                style: TextStyle(
                  fontSize: subtitleFontSize,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryBadge(bool isTablet) {
    final categoryColor = _getSafeCategoryColor(task.category.color);

    return Container(
      constraints: BoxConstraints(
        maxWidth: isTablet ? 80.0 : 60.0,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 8.0 : 6.0,
        vertical: isTablet ? 4.0 : 3.0,
      ),
      decoration: BoxDecoration(
        color: categoryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: categoryColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            task.category.icon,
            style: TextStyle(
              fontSize: isTablet ? 12.0 : 10.0,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              task.category.name,
              style: TextStyle(
                fontSize: isTablet ? 10.0 : 8.0,
                fontWeight: FontWeight.w500,
                color: categoryColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityBadge(Color priorityColor, bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 8.0 : 6.0,
        vertical: isTablet ? 4.0 : 3.0,
      ),
      decoration: BoxDecoration(
        color: priorityColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: priorityColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.priority_high_rounded,
            size: isTablet ? 12.0 : 10.0,
            color: priorityColor,
          ),
          const SizedBox(width: 2),
          Text(
            task.priority.displayName,
            style: TextStyle(
              fontSize: isTablet ? 10.0 : 8.0,
              fontWeight: FontWeight.w500,
              color: priorityColor,
            ),
          ),
        ],
      ),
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

  Color _getSafeCategoryColor(String colorString) {
    try {
      return Color(int.parse(colorString));
    } catch (_) {
      return const Color(0xFF42A5F5);
    }
  }

  String _formatDateTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);

    String datePart;
    if (taskDate == today) {
      datePart = "Aujourd'hui";
    } else if (taskDate == today.subtract(const Duration(days: 1))) {
      datePart = 'Hier';
    } else if (taskDate == today.add(const Duration(days: 1))) {
      datePart = 'Demain';
    } else {
      datePart = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
    }

    final timePart = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return '$datePart - $timePart';
  }
}

// Extension pour TaskProvider
extension TaskProviderExtension on TaskProvider {
  List<Task> getRecentTasks({int limit = 5}) {
    return tasks
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt))
      ..take(limit)
          .toList();
  }

  List<Task> getUpcomingTasks() {
    final now = DateTime.now();
    final nextWeek = now.add(const Duration(days: 7));
    return tasks.where((task) =>
    !task.isCompleted &&
        task.dueDate.isAfter(now) &&
        task.dueDate.isBefore(nextWeek))
        .toList();
  }
}