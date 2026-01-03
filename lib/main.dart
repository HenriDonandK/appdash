import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/lockmode_page.dart';
import 'pages/streak_page.dart';
import 'pages/profile_page.dart';

void main() {
  runApp(const AppDashApp());
}

class AppDashApp extends StatelessWidget {
  const AppDashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "AppDash MVP",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: "/login",
      routes: {
        "/login": (_) => const LoginPage(),
        "/dashboard": (_) => const DashboardPage(),
        "/lockmode": (_) => const LockModePage(),
        "/streak": (_) => const StreakPage(),
        "/profile": (_) => const ProfilePage(),
      },
    );
  }
}
