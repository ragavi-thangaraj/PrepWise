import 'package:flutter/material.dart';
import 'login.dart';
import 'signup_page.dart';
import 'onboarding_screen.dart';
import 'chatbot_page.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PrepWise',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/onboarding': (context) => OnboardingScreen(),
        '/signup': (context) => SignupPage(),
        '/chatbot': (context) => ChatBotPage(),
        '/login': (context) => const LoginPage(), // Temporarily disabled
      },
    );
  }
}
