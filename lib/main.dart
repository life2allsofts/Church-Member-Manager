// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/import_screen.dart';
import 'screens/members_list_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/leaders_screen.dart';

void main() {
  runApp(const ChurchMemberApp());
}

class ChurchMemberApp extends StatelessWidget {
  const ChurchMemberApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Church Member Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/import': (context) => const ImportScreen(),
        '/members': (context) => const MembersListScreen(),
        '/schedule': (context) => const ScheduleScreen(),
        '/leaders': (context) => const LeadersScreen(),
      },
    );
  }
}