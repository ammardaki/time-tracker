import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider/time_entry_provider.dart';
import 'screens/add_task_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_time_entry_screen.dart';
import 'screens/project_task_screen.dart';

void main() {
  runApp(const TimeTrackerApp());
}

class TimeTrackerApp extends StatelessWidget {
  const TimeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TimeEntryProvider(),
      child: MaterialApp(
        title: 'Time Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        routes: {
          '/': (_) =>  HomeScreen(),
          '/add': (_) =>  AddTimeEntryScreen(),
            '/tasks': (context) => const TaskManagementScreen(),

          '/projects': (_) =>  ProjectTaskScreen(),
            '/addTask': (context) =>  AddTaskScreen(), // ✅ جديد
        },
      ),
    );
  }
}
