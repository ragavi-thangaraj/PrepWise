import 'package:flutter/material.dart';
import 'login.dart';
import 'signup_page.dart';
import 'onboarding_screen.dart';
import 'chatbot_page.dart';


void main() {
  runApp(PrepwiseApp());
}

class PrepwiseApp extends StatefulWidget {
  @override
  State<PrepwiseApp> createState() => _PrepwiseAppState();
}

class _PrepwiseAppState extends State<PrepwiseApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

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
      themeMode: _themeMode,
      initialRoute: '/',
      routes: {
        '/login': (context) => const LoginPage(),
        '/': (context) => ChatBotPage(onToggleTheme: _toggleTheme, themeMode: _themeMode),
        '/signup': (context) => SignupPage(),
        '/chatbot': (context) => ChatBotPage(onToggleTheme: _toggleTheme, themeMode: _themeMode),
      },
    );
  }
}
