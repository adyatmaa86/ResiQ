import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> clearSession() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
}

void redirectToLogin() {
  final navigator = appNavigatorKey.currentState;
  if (navigator != null) {
    ScaffoldMessenger.of(navigator.context).showSnackBar(
      const SnackBar(
        content: Text('Sesi berakhir, silakan masuk kembali.'),
        backgroundColor: Colors.orange,
      ),
    );
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}

Future<bool> handleUnauthorized(int statusCode) async {
  if (statusCode != 401) return false;
  await clearSession();
  redirectToLogin();
  return true;
}
