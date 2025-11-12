// widgets/filter_chips.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/filter_provider.dart';

class FilterChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    final mediaQuery = MediaQuery.of(context);

    if (!filterProvider.hasActiveFilters) {
      return SizedBox.shrink();
    }

    return Container(
      height: mediaQuery.size.width < 400 ? 80 : 60,
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (filterProvider.selectedCategories.isNotEmpty)
              _FilterChip(
                label: '${filterProvider.selectedCategories.length} catégorie(s)',
                onClear: filterProvider.clearCategoryFilters,
              ),
            if (filterProvider.selectedPriorities.isNotEmpty)
              _FilterChip(
                label: '${filterProvider.selectedPriorities.length} priorité(s)',
                onClear: filterProvider.clearPriorityFilters,
              ),
            if (filterProvider.selectedDate != null)
              _FilterChip(
                label: 'Date spécifique',
                onClear: filterProvider.clearDateFilter,
              ),
            if (filterProvider.isCompleted != null)
              _FilterChip(
                label: filterProvider.isCompleted! ? 'Terminées' : 'En cours',
                onClear: filterProvider.clearCompletionFilter,
              ),
            SizedBox(width: 8),
            _ClearAllChip(onClear: filterProvider.clearAllFilters),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onClear;

  const _FilterChip({
    required this.label,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: InputChip(
        label: Text(
          label,
          style: TextStyle(fontSize: 12),
        ),
        onDeleted: onClear,
        deleteIcon: Icon(Icons.close, size: 16),
        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _ClearAllChip extends StatelessWidget {
  final VoidCallback onClear;

  const _ClearAllChip({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        'Tout effacer',
        style: TextStyle(fontSize: 12),
      ),
      onPressed: onClear,
      backgroundColor: Theme.of(context).colorScheme.surface,
      labelStyle: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}