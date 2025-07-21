import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login.dart';
import 'signup_page.dart';
import 'onboarding_screen.dart';
import 'chatbot_page.dart';
import 'home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'code_gear_page.dart';
import 'package:prepwise/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(PrepwiseApp());
}

class PrepwiseApp extends StatefulWidget {
  @override
  State<PrepwiseApp> createState() => _PrepwiseAppState();
}

class _PrepwiseAppState extends State<PrepwiseApp> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, themeMode, _) {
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
          themeMode: themeMode,
          initialRoute: user == null ? '/signup' : '/home',
          routes: {
            '/login': (context) => const LoginPage(),
            '/signup': (context) => SignupPage(),
            '/chatbot': (context) => ChatBotPage(),
            '/home': (context) => HomePage(),
            '/codegear': (context) => CodeGearPage(),
          },
        );
      },
    );
  }
}
