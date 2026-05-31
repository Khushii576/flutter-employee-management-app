import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/employee.dart';

class EmployeeService {
  static const String _endpoint = 'https://dummyjson.com/users?limit=100';

  Future<List<Employee>> fetchEmployees() async {
    final response = await http.get(Uri.parse(_endpoint));

    if (response.statusCode != 200) {
      throw Exception('Failed to load employees. Please try again later.');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final users = decoded['users'] as List<dynamic>?;

    if (users == null) {
      throw Exception('Employee data is not available right now.');
    }

    return users
        .map((item) => Employee.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}