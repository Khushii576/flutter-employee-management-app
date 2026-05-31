import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/employee_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final employeeController = context.watch<EmployeeController>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    child: Text(
                      authController.displayName.isNotEmpty ? authController.displayName[0].toUpperCase() : 'H',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(authController.displayName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(authController.role),
                        const SizedBox(height: 12),
                        Text('${employeeController.totalEmployees} employees loaded'),
                        Text('${employeeController.favoriteCount} favorites saved'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.verified_outlined),
                  title: Text('Access Level'),
                  subtitle: Text('HR User'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.filter_list_outlined),
                  title: const Text('Current Filter'),
                  subtitle: Text(employeeController.selectedDepartment),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sort_outlined),
                  title: const Text('Current Sort'),
                  subtitle: Text(_sortModeLabel(employeeController.sortMode)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sync_outlined),
                  title: const Text('Refresh Employees'),
                  subtitle: const Text('Reload data from API'),
                  trailing: employeeController.isLoading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.chevron_right),
                  onTap: employeeController.isLoading ? null : employeeController.loadEmployees,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  subtitle: const Text('Go back to login'),
                  onTap: authController.signOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _sortModeLabel(EmployeeSortMode sortMode) {
    switch (sortMode) {
      case EmployeeSortMode.name:
        return 'Name';
      case EmployeeSortMode.department:
        return 'Department';
      case EmployeeSortMode.company:
        return 'Company';
    }
  }
}