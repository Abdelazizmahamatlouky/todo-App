import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/priority.dart';

class FilterProvider with ChangeNotifier {
  Set<String> _selectedCategories = {};
  Set<Priority> _selectedPriorities = {};
  DateTime? _selectedDate;
  bool? _isCompleted;

  Set<String> get selectedCategories => _selectedCategories;
  Set<Priority> get selectedPriorities => _selectedPriorities;
  DateTime? get selectedDate => _selectedDate;
  bool? get isCompleted => _isCompleted;

  bool get hasActiveFilters {
    return _selectedCategories.isNotEmpty ||
        _selectedPriorities.isNotEmpty ||
        _selectedDate != null ||
        _isCompleted != null;
  }

  void toggleCategory(String categoryId) {
    if (_selectedCategories.contains(categoryId)) {
      _selectedCategories.remove(categoryId);
    } else {
      _selectedCategories.add(categoryId);
    }
    notifyListeners();
  }

  void togglePriority(Priority priority) {
    if (_selectedPriorities.contains(priority)) {
      _selectedPriorities.remove(priority);
    } else {
      _selectedPriorities.add(priority);
    }
    notifyListeners();
  }

  void setDate(DateTime? date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setCompletionStatus(bool? status) {
    _isCompleted = status;
    notifyListeners();
  }

  void clearAllFilters() {
    _selectedCategories.clear();
    _selectedPriorities.clear();
    _selectedDate = null;
    _isCompleted = null;
    notifyListeners();
  }

  void clearCategoryFilters() {
    _selectedCategories.clear();
    notifyListeners();
  }

  void clearPriorityFilters() {
    _selectedPriorities.clear();
    notifyListeners();
  }

  void clearDateFilter() {
    _selectedDate = null;
    notifyListeners();
  }

  void clearCompletionFilter() {
    _isCompleted = null;
    notifyListeners();
  }
}