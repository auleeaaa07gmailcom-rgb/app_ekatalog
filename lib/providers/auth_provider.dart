import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  final List<UserModel> _dummyUsers = [
    UserModel(
      id: 'u1',
      username: 'admin',
      password: '123',
      fullName: 'Administrator Sayur',
      role: UserRole.admin,
    ),
    UserModel(
      id: 'u2',
      username: 'user',
      password: '123',
      fullName: 'Budi Santoso',
      role: UserRole.user,
    ),
  ];

  List<UserModel> get allUsers => [..._dummyUsers];

  Future<bool> login(String username, String password) async {
    try {
      final user = _dummyUsers.firstWhere(
        (u) => u.username == username && u.password == password,
      );
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  Future<String?> register(String username, String fullName, String password) async {
    // Check if username already exists
    final exists = _dummyUsers.any((u) => u.username == username);
    if (exists) {
      return "Username sudah terpakai!";
    }

    final newUser = UserModel(
      id: DateTime.now().toString(),
      username: username,
      fullName: fullName,
      password: password,
      role: UserRole.user,
    );

    _dummyUsers.add(newUser);
    notifyListeners();
    return null; // No error
  }

  // --- User Management Logic ---

  void addUser(UserModel user) {
    _dummyUsers.add(user);
    notifyListeners();
  }

  void updateUser(UserModel user) {
    final index = _dummyUsers.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      _dummyUsers[index] = user;
      // Update current user if the profile being edited is the logged-in user
      if (_currentUser?.id == user.id) {
        _currentUser = user;
      }
      notifyListeners();
    }
  }

  void deleteUser(String id) {
    // Admin cannot delete themselves
    if (_currentUser?.id == id) return;
    
    _dummyUsers.removeWhere((u) => u.id == id);
    notifyListeners();
  }

  void updateProfile(String fullName, String password) {
    if (_currentUser != null) {
      final updatedUser = UserModel(
        id: _currentUser!.id,
        username: _currentUser!.username,
        password: password,
        fullName: fullName,
        role: _currentUser!.role,
      );
      updateUser(updatedUser);
    }
  }
}
