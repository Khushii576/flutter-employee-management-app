import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/employee_controller.dart';
import '../models/employee.dart';
import 'employee_details_screen.dart';

class EmployeeListScreen extends StatelessWidget {
  const EmployeeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final employeeController = context.watch<EmployeeController>();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Employees', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                Text('${employeeController.filteredEmployees.length}/${employeeController.totalEmployees}'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _EmployeeToolbar(employeeController: employeeController),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: employeeController.loadEmployees,
              child: _EmployeeListBody(employeeController: employeeController),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmployeeToolbar extends StatelessWidget {
  const _EmployeeToolbar({required this.employeeController});

  final EmployeeController employeeController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: employeeController.departments.length,
            separatorBuilder: (context, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final department = employeeController.departments[index];
              final isSelected = employeeController.selectedDepartment == department;

              return ChoiceChip(
                label: Text(department),
                selected: isSelected,
                onSelected: (_) => employeeController.setDepartmentFilter(department),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<EmployeeSortMode>(
          initialValue: employeeController.sortMode,
          decoration: const InputDecoration(
            labelText: 'Sort employees',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: EmployeeSortMode.name, child: Text('Name')),
            DropdownMenuItem(value: EmployeeSortMode.department, child: Text('Department')),
            DropdownMenuItem(value: EmployeeSortMode.company, child: Text('Company')),
          ],
          onChanged: (value) {
            if (value != null) {
              employeeController.setSortMode(value);
            }
          },
        ),
      ],
    );
  }
}

class _EmployeeListBody extends StatelessWidget {
  const _EmployeeListBody({required this.employeeController});

  final EmployeeController employeeController;

  @override
  Widget build(BuildContext context) {
    if (employeeController.isLoading) {
      return ListView(
        children: [
          const SizedBox(height: 200),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (employeeController.errorMessage != null) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
                const SizedBox(height: 12),
                Text(employeeController.errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: employeeController.loadEmployees, child: const Text('Retry')),
              ],
            ),
          ),
        ],
      );
    }

    final employees = employeeController.filteredEmployees;

    if (employees.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 140),
          Center(child: Text('No employees found for this filter.')),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: employees.length,
      separatorBuilder: (context, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _EmployeeCard(employee: employees[index]),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final employeeController = context.read<EmployeeController>();

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => EmployeeDetailsScreen(employee: employee)),
          );
        },
        child: ListTile(
          leading: CircleAvatar(backgroundImage: NetworkImage(employee.image)),
          title: Text(employee.fullName),
          subtitle: Text('${employee.department} • ${employee.companyName}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Toggle favorite',
                onPressed: () => employeeController.toggleFavorite(employee),
                icon: Icon(
                  employeeController.isFavorite(employee) ? Icons.star : Icons.star_border,
                  color: employeeController.isFavorite(employee) ? Colors.amber : null,
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}