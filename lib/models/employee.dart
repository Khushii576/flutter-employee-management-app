class Employee {
  const Employee({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.gender,
    required this.image,
    required this.companyName,
    required this.title,
    required this.department,
    required this.address,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String gender;
  final String image;
  final String companyName;
  final String title;
  final String department;
  final String address;

  String get fullName => '$firstName $lastName';

  factory Employee.fromJson(Map<String, dynamic> json) {
    final company = json['company'] as Map<String, dynamic>?;
    final address = json['address'] as Map<String, dynamic>?;

    return Employee(
      id: json['id'] as int,
      firstName: (json['firstName'] ?? '') as String,
      lastName: (json['lastName'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      gender: (json['gender'] ?? '') as String,
      image: (json['image'] ?? '') as String,
      companyName: (company?['name'] ?? 'Unknown Company') as String,
      title: (company?['title'] ?? 'Employee') as String,
      department: (company?['department'] ?? 'General') as String,
      address: [
        address?['address'],
        address?['city'],
        address?['state'],
      ].whereType<String>().join(', '),
    );
  }
}