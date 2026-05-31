import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/employee_controller.dart';
import '../models/employee.dart';
import 'employee_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final employeeController = context.watch<EmployeeController>();
    final favoriteEmployees = employeeController.favoriteEmployees;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: employeeController.loadEmployees,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Favorites', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('${favoriteEmployees.length} saved employee(s)'),
            const SizedBox(height: 16),
            if (employeeController.isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 120),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (employeeController.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 120),
                child: Center(child: Text(employeeController.errorMessage!)),
              )
            else if (favoriteEmployees.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 120),
                child: Center(child: Text('Tap the star on an employee to save it here.')),
              )
            else
              ...favoriteEmployees.map(
                (employee) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _FavoriteTile(employee: employee),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final employeeController = context.read<EmployeeController>();

    return Card(
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => EmployeeDetailsScreen(employee: employee)),
          );
        },
        leading: CircleAvatar(backgroundImage: NetworkImage(employee.image)),
        title: Text(employee.fullName),
        subtitle: Text(employee.department),
        trailing: IconButton(
          tooltip: 'Remove favorite',
          onPressed: () => employeeController.toggleFavorite(employee),
          icon: const Icon(Icons.star, color: Colors.amber),
        ),
      ),
    );
  }
}