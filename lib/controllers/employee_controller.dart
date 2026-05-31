import 'package:flutter/foundation.dart';

import '../models/employee.dart';
import '../services/employee_service.dart';

enum EmployeeSortMode {
  name,
  department,
  company,
}

class EmployeeController extends ChangeNotifier {
  EmployeeController(this._service);

  final EmployeeService _service;

  bool _isLoading = false;
  String? _errorMessage;
  List<Employee> _employees = [];
  String _selectedDepartment = 'All';
  EmployeeSortMode _sortMode = EmployeeSortMode.name;
  final Set<int> _favoriteEmployeeIds = {};

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Employee> get employees => List.unmodifiable(_employees);
  String get selectedDepartment => _selectedDepartment;
  EmployeeSortMode get sortMode => _sortMode;

  bool isFavorite(Employee employee) => _favoriteEmployeeIds.contains(employee.id);

  int get favoriteCount => _favoriteEmployeeIds.length;

  List<Employee> get favoriteEmployees => _employees.where(isFavorite).toList();

  List<Employee> get recentEmployees => _employees.take(5).toList();
  int get totalEmployees => _employees.length;
  int get maleCount => _employees.where((employee) => employee.gender.toLowerCase() == 'male').length;
  int get femaleCount => _employees.where((employee) => employee.gender.toLowerCase() == 'female').length;

  List<String> get departments {
    final departmentSet = _employees
        .map((employee) => employee.department.trim())
        .where((department) => department.isNotEmpty)
        .toSet()
        .toList()
      ..sort((left, right) => left.toLowerCase().compareTo(right.toLowerCase()));

    return ['All', ...departmentSet];
  }

  List<Employee> get filteredEmployees {
    final filtered = _selectedDepartment == 'All'
        ? _employees
        : _employees.where((employee) => employee.department == _selectedDepartment).toList();

    final sorted = List<Employee>.from(filtered)..sort(_compareEmployees);
    return sorted;
  }

  List<MapEntry<String, int>> get departmentBreakdown {
    final counts = <String, int>{};

    for (final employee in _employees) {
      counts[employee.department] = (counts[employee.department] ?? 0) + 1;
    }

    final entries = counts.entries.toList()
      ..sort((left, right) {
        final countCompare = right.value.compareTo(left.value);
        if (countCompare != 0) {
          return countCompare;
        }
        return left.key.toLowerCase().compareTo(right.key.toLowerCase());
      });

    return entries.take(4).toList();
  }

  void setDepartmentFilter(String department) {
    if (_selectedDepartment == department) {
      return;
    }

    _selectedDepartment = department;
    notifyListeners();
  }

  void setSortMode(EmployeeSortMode sortMode) {
    if (_sortMode == sortMode) {
      return;
    }

    _sortMode = sortMode;
    notifyListeners();
  }

  void toggleFavorite(Employee employee) {
    if (_favoriteEmployeeIds.contains(employee.id)) {
      _favoriteEmployeeIds.remove(employee.id);
    } else {
      _favoriteEmployeeIds.add(employee.id);
    }

    notifyListeners();
  }

  List<Employee> searchEmployees(String query) {
    final searchText = query.trim().toLowerCase();

    final results = _employees.where((employee) {
      if (searchText.isEmpty) {
        return true;
      }

      return employee.fullName.toLowerCase().contains(searchText) ||
          employee.email.toLowerCase().contains(searchText) ||
          employee.companyName.toLowerCase().contains(searchText) ||
          employee.department.toLowerCase().contains(searchText);
    }).toList();

    results.sort(_compareEmployees);
    return results;
  }

  int _compareEmployees(Employee left, Employee right) {
    switch (_sortMode) {
      case EmployeeSortMode.department:
        final departmentCompare = left.department.toLowerCase().compareTo(right.department.toLowerCase());
        if (departmentCompare != 0) {
          return departmentCompare;
        }
        return left.fullName.toLowerCase().compareTo(right.fullName.toLowerCase());
      case EmployeeSortMode.company:
        final companyCompare = left.companyName.toLowerCase().compareTo(right.companyName.toLowerCase());
        if (companyCompare != 0) {
          return companyCompare;
        }
        return left.fullName.toLowerCase().compareTo(right.fullName.toLowerCase());
      case EmployeeSortMode.name:
        return left.fullName.toLowerCase().compareTo(right.fullName.toLowerCase());
    }
  }

  Future<void> loadEmployees() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _employees = await _service.fetchEmployees();
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      _employees = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}