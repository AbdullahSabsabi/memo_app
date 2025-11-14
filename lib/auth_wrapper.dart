import 'package:flutter/material.dart';
import 'package:memo/navigation_bar.dart';
import 'package:memo/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool? _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final bool loggedIn = prefs.getBool('is_logged_in') ?? false;

    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isLoggedIn = loggedIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoggedIn == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.brown)),
      );
    }

    if (_isLoggedIn == true) {
      return MainNavigationWrapper();
    } else {
      return LoginScreen();
    }
  }
}
