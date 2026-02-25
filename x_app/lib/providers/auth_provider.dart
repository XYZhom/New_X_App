import 'package:flutter/material.dart';
import '../models/user.dart';
import '../database/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  User? get currentUser => _currentUser;

  Future<bool> login(String email, String password) async {
  print('Попытка входа: email=$email');
  final db = DatabaseHelper();
  final user = await db.getUserByEmail(email);
  if (user != null && user.password == password) {
    print('Успешный вход для пользователя: ${user.id}');
    _currentUser = user;
    notifyListeners();
    return true;
  }
  print('Неудачная попытка входа');
  return false;
}

Future<bool> register(String name, String email, String password) async {
  print('Попытка регистрации: name=$name, email=$email');
  final db = DatabaseHelper();
  final existing = await db.getUserByEmail(email);
  if (existing != null) {
    print('Email уже занят');
    return false;
  }
  final newUser = User(name: name, email: email, password: password);
  final id = await db.insertUser(newUser);
  print('Пользователь создан с id=$id');
  _currentUser = User(id: id, name: name, email: email, password: password);
  notifyListeners();
  return true;
}

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}