import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends ChangeNotifier {
  bool isLoggedIn = false;
  String username = '';

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    username = prefs.getString('username') ?? '';
    notifyListeners();
  }

  Future<bool> login(String user, String pass) async {
    final prefs = await SharedPreferences.getInstance();
    if (user == prefs.getString('reg_user') && pass == prefs.getString('reg_pass')) {
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', user);
      isLoggedIn = true;
      username = user;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> register(String user, String pass) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reg_user', user);
    await prefs.setString('reg_pass', pass);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('username');
    isLoggedIn = false;
    notifyListeners();
  }
}