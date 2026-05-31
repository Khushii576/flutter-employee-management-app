import 'package:flutter/foundation.dart';

class AuthController extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isBusy = false;
  String _displayName = 'HR Admin';
  String _role = 'Human Resources';

  bool get isLoggedIn => _isLoggedIn;
  bool get isBusy => _isBusy;
  String get displayName => _displayName;
  String get role => _role;

  Future<void> signIn({required String email, required String password}) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      throw Exception('Please enter both email and password.');
    }

    _isBusy = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 800));

    _displayName = email.split('@').first.isEmpty ? 'HR Admin' : email.split('@').first;
    _role = 'Human Resources';
    _isLoggedIn = true;
    _isBusy = false;
    notifyListeners();
  }

  void signOut() {
    _isLoggedIn = false;
    _isBusy = false;
    notifyListeners();
  }
}