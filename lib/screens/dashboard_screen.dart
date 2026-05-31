import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/employee_controller.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final employeeController = context.watch<EmployeeController>();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: employeeController.loadEmployees,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(width: 165, child: _MetricCard(label: 'Total Employees', value: '${employeeController.totalEmployees}', icon: Icons.groups)),
                SizedBox(width: 165, child: _MetricCard(label: 'Male', value: '${employeeController.maleCount}', icon: Icons.male)),
                SizedBox(width: 165, child: _MetricCard(label: 'Female', value: '${employeeController.femaleCount}', icon: Icons.female)),
                SizedBox(width: 165, child: _MetricCard(label: 'Favorites', value: '${employeeController.favoriteCount}', icon: Icons.star)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Department Snapshot', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (employeeController.departmentBreakdown.isEmpty)
              const Text('No departments available yet.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: employeeController.departmentBreakdown
                    .map(
                      (entry) => Chip(
                        label: Text('${entry.key} (${entry.value})'),
                        avatar: const Icon(Icons.business_outlined, size: 18),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 16),
            const Text('Recent Employees', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (employeeController.isLoading)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (employeeController.errorMessage != null)
              Center(
                child: Column(
                  children: [
                    Text(employeeController.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: employeeController.loadEmployees, child: const Text('Retry')),
                  ],
                ),
              )
            else
              ...employeeController.recentEmployees.map((employee) => Card(
                    child: ListTile(
                      leading: CircleAvatar(backgroundImage: NetworkImage(employee.image)),
                      title: Text(employee.fullName),
                      subtitle: Text(employee.department),
                      trailing: employeeController.isFavorite(employee) ? const Icon(Icons.star, color: Colors.amber) : null,
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
