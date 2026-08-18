import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pengguna.dart';

class SessionService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserData = 'user_data';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';

  Future<void> saveSession(Pengguna pengguna) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, pengguna.id?.toString() ?? '');
    await prefs.setString(_keyUserEmail, pengguna.email);
    await prefs.setString(_keyUserData, jsonEncode(pengguna.toJson()));
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  Future<Pengguna?> getSessionUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogged = prefs.getBool(_keyIsLoggedIn) ?? false;
    if (!isLogged) return null;

    final userJsonStr = prefs.getString(_keyUserData);
    if (userJsonStr == null || userJsonStr.isEmpty) return null;

    try {
      final Map<String, dynamic> json = jsonDecode(userJsonStr);
      return Pengguna.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<String?> getSavedUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  Future<String?> getSavedUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUserData);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserEmail);
    await prefs.clear();
  }
}
