import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management_app/main.dart';

void main() {
  testWidgets('shows the login screen by default', (WidgetTester tester) async {
    await tester.pumpWidget(const EmployeeManagementApp());

    expect(find.text('Simple login screen for demo.'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
