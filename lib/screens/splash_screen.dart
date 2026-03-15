import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/page_transition.dart';
import 'dashboard_screen.dart'; // Import Dashboard instead of Department
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;
        Navigator.pushReplacement(
          context,
          FadePageRoute(
            // Now correctly pointing to DashboardScreen
            page: user == null ? const LoginScreen() : const DashboardScreen(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Ensure consistent background
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.auto_stories_rounded, size: 80, color: Colors.greenAccent),
            SizedBox(height: 24),
            Text(
              'EngiNotes',
              style: TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Engineering Notes Simplified',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
