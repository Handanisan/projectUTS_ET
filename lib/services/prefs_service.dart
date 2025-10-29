// lib/services/prefs_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';

class PrefsService {
  static const _keyLoggedIn = 'logged_in';
  static const _keyUser = 'current_user';

  Future<void> saveUser(Student s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, jsonEncode(s.toJson()));
    await prefs.setBool(_keyLoggedIn, true);
  }

  Future<Student?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyUser);
    if (jsonStr == null) return null;
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return Student.fromJson(map);
  }

  Future<void> updateUser(Student s) async => saveUser(s);

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
    await prefs.setBool(_keyLoggedIn, false);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }
}
