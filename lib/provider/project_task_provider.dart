// import 'package:flutter/material.dart';
// import '../models/project.dart';
// import '../models/task.dart';
// import '../models/time_entry.dart';

// class ProjectTaskProvider extends ChangeNotifier {
//   List<Project> projects = [];
//   List<TimeEntry> timeEntries = [];

//   ProjectTaskProvider() {
//     // مشاريع ومهام افتراضية للتجربة
//     projects = [
//       Project(
//         id: 'p1',
//         name: 'Project 1',
//         tasks: [
//           Task(id: 't1', name: 'Task 1'),
//           Task(id: 't2', name: 'Task 2'),
//         ],
//       ),
//       Project(
//         id: 'p2',
//         name: 'Project 2',
//         tasks: [
//           Task(id: 't3', name: 'Task 3'),
//           Task(id: 't4', name: 'Task 4'),
//         ],
//       ),
//     ];
//   }

//   void addTimeEntry(TimeEntry entry) {
//     timeEntries.add(entry);
//     notifyListeners();
//   }
// }
