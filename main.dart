import 'package:flutter/material.dart';
import 'lib/code_gear_page.dart';
import 'lib/theme_controller.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Prepwise',
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: Color(0xFF4F3CFF),
            scaffoldBackgroundColor: Color(0xFFF6F8FB),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.white,
              iconTheme: IconThemeData(color: Colors.black87),
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: Color(0xFF4F3CFF),
            scaffoldBackgroundColor: Color(0xFF181A20),
            appBarTheme: AppBarTheme(
              backgroundColor: Color(0xFF23243A),
              iconTheme: IconThemeData(color: Colors.white),
            ),
          ),
          themeMode: mode,
          home: CodeGearPage(),
        );
      },
    );
  }
}
