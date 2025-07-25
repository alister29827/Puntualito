import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/attendance_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/note_screen.dart';
import 'screens/adjust_screen.dart';

void main() {
  runApp(const AsistApp());
}

class AsistApp extends StatelessWidget {
  const AsistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'puntualito',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/login',
      onGenerateRoute: (settings) {
        if (settings.name == '/login') {
          return MaterialPageRoute(builder: (_) => LoginScreen());
        }
        if (settings.name == '/home') {
          final args = settings.arguments as Map<String, dynamic>?;
          final employee = args?['employee'];
          return MaterialPageRoute(
            builder: (_) => HomeScreen(employee: employee),
          );
        }
        if (settings.name == '/attendance' || settings.name == '/') {
          final args = settings.arguments as Map<String, dynamic>?;
          final employee = args?['employee'];
          return MaterialPageRoute(
            builder: (_) => AttendanceScreen(employee: employee ?? {}),
          );
        }
        if (settings.name == '/schedule') {
          final args = settings.arguments as Map<String, dynamic>?;
          final employee = args?['employee'];
          return MaterialPageRoute(
            builder: (_) => ScheduleScreen(employee: employee ?? {}),
          );
        }
        if (settings.name == '/note') {
          final args = settings.arguments as Map<String, dynamic>?;
          final employee = args?['employee'];
          return MaterialPageRoute(
            builder: (_) => NoteScreen(employee: employee ?? {}),
          );
        }
        if (settings.name == '/adjust') {
          final args = settings.arguments as Map<String, dynamic>?;
          final employee = args?['employee'];
          return MaterialPageRoute(
            builder: (_) => AdjustScreen(employee: employee ?? {}),
          );
        }
        return null;
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

// changed in this State, which causes it to rerun the build method below
