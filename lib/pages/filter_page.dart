import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/filter_provider.dart';
import '../models/category.dart';
import '../models/priority.dart';
import '../services/database_service.dart';

class FilterPage extends StatefulWidget {
  @override
  _FilterPageState createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  List<Category>? _categories; // nullable avant chargement

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() async {
    final categories = await DatabaseService.getCategories();
    setState(() {
      _categories = categories;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Filtres'),
        actions: [
          if (filterProvider.hasActiveFilters)
            TextButton(
              onPressed: filterProvider.clearAllFilters,
              child: Text(
                'Tout effacer',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: _categories == null
          ? Center(child: CircularProgressIndicator())
          : ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildCategorySection(filterProvider),
          SizedBox(height: 24),
          _buildPrioritySection(filterProvider),
          SizedBox(height: 24),
          _buildDateSection(filterProvider),
          SizedBox(height: 24),
          _buildCompletionSection(filterProvider),
        ],
      ),
    );
  }

  Widget _buildCategorySection(FilterProvider filterProvider) {
    if (_categories == null || _categories!.isEmpty) return SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catégories',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories!.map((category) {
            final isSelected = filterProvider.selectedCategories.contains(category.id);
            Color? bgColor;
            try {
              bgColor = isSelected ? Color(int.parse(category.color)) : null;
            } catch (_) {
              bgColor = isSelected ? Colors.grey : null;
            }
            return FilterChip(
              label: Text(category.name),
              selected: isSelected,
              onSelected: (selected) {
                filterProvider.toggleCategory(category.id);
              },
              backgroundColor: bgColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : null,
              ),
            );
          }).toList(),
        ),
        if (filterProvider.selectedCategories.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: TextButton(
              onPressed: filterProvider.clearCategoryFilters,
              child: Text('Effacer les catégories'),
            ),
          ),
      ],
    );
  }

  Widget _buildPrioritySection(FilterProvider filterProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priorités',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: Priority.values.map((priority) {
            final isSelected = filterProvider.selectedPriorities.contains(priority);
            return FilterChip(
              label: Text(priority.displayName),
              selected: isSelected,
              onSelected: (selected) {
                filterProvider.togglePriority(priority);
              },
              backgroundColor: isSelected ? _getPriorityColor(priority) : null,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : null,
              ),
            );
          }).toList(),
        ),
        if (filterProvider.selectedPriorities.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: TextButton(
              onPressed: filterProvider.clearPriorityFilters,
              child: Text('Effacer les priorités'),
            ),
          ),
      ],
    );
  }

  Widget _buildDateSection(FilterProvider filterProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        ListTile(
          leading: Icon(Icons.calendar_today),
          title: Text(
            filterProvider.selectedDate != null
                ? '${filterProvider.selectedDate!.day}/${filterProvider.selectedDate!.month}/${filterProvider.selectedDate!.year}'
                : 'Toutes les dates',
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (filterProvider.selectedDate != null)
                IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: filterProvider.clearDateFilter,
                ),
              Icon(Icons.arrow_drop_down),
            ],
          ),
          onTap: () => _selectDate(filterProvider),
        ),
      ],
    );
  }

  Widget _buildCompletionSection(FilterProvider filterProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'État',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text('Toutes'),
              selected: filterProvider.isCompleted == null,
              onSelected: (_) => filterProvider.setCompletionStatus(null),
            ),
            ChoiceChip(
              label: Text('Terminées'),
              selected: filterProvider.isCompleted == true,
              onSelected: (_) => filterProvider.setCompletionStatus(true),
            ),
            ChoiceChip(
              label: Text('En cours'),
              selected: filterProvider.isCompleted == false,
              onSelected: (_) => filterProvider.setCompletionStatus(false),
            ),
          ],
        ),
      ],
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return Colors.red;
      case Priority.medium:
        return Colors.orange;
      case Priority.low:
        return Colors.green;
    }
  }

  Future<void> _selectDate(FilterProvider filterProvider) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: filterProvider.selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      filterProvider.setDate(picked);
    }
  }
}
