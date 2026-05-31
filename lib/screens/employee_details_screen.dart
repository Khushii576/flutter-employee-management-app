import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/employee_controller.dart';
import '../models/employee.dart';

class EmployeeDetailsScreen extends StatelessWidget {
  const EmployeeDetailsScreen({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final employeeController = context.watch<EmployeeController>();
    final isFavorite = employeeController.isFavorite(employee);

    return Scaffold(
      appBar: AppBar(
        title: Text(employee.fullName),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove favorite' : 'Mark favorite',
            onPressed: () => employeeController.toggleFavorite(employee),
            icon: Icon(isFavorite ? Icons.star : Icons.star_border),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CircleAvatar(radius: 48, backgroundImage: NetworkImage(employee.image)),
                      const SizedBox(height: 16),
                      Text(employee.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(employee.title),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          Chip(label: Text(employee.department)),
                          Chip(label: Text(employee.companyName)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _InfoCard(
                icon: Icons.email_outlined,
                title: 'Email',
                value: employee.email,
              ),
              _InfoCard(
                icon: Icons.phone_outlined,
                title: 'Phone',
                value: employee.phone,
              ),
              _InfoCard(
                icon: Icons.location_on_outlined,
                title: 'Address',
                value: employee.address.isEmpty ? 'Not available' : employee.address,
              ),
              _InfoCard(
                icon: Icons.badge_outlined,
                title: 'Department',
                value: employee.department,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.value});

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
