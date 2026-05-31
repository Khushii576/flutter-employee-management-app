import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/employee_controller.dart';
import '../models/employee.dart';
import 'employee_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final employeeController = context.watch<EmployeeController>();
    final filteredEmployees = employeeController.searchEmployees(_query);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Search', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search employees',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('${filteredEmployees.length} result(s) found'),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: employeeController.isLoading
                ? const Center(child: CircularProgressIndicator())
                : employeeController.errorMessage != null
                    ? Center(child: Text(employeeController.errorMessage!))
                    : filteredEmployees.isEmpty
                        ? const Center(child: Text('No matching employees found.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredEmployees.length,
                            separatorBuilder: (context, _) => const SizedBox(height: 8),
                            itemBuilder: (context, index) => _SearchResultTile(employee: filteredEmployees[index]),
                          ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final employeeController = context.watch<EmployeeController>();

    return Card(
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => EmployeeDetailsScreen(employee: employee)),
          );
        },
        leading: CircleAvatar(backgroundImage: NetworkImage(employee.image)),
        title: Text(employee.fullName),
        subtitle: Text('${employee.email}\n${employee.department}'),
        isThreeLine: true,
        trailing: IconButton(
          onPressed: () => employeeController.toggleFavorite(employee),
          icon: Icon(
            employeeController.isFavorite(employee) ? Icons.star : Icons.star_border,
            color: employeeController.isFavorite(employee) ? Colors.amber : null,
          ),
        ),
      ),
    );
  }
}