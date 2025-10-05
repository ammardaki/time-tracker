import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

import '../models/time_entry.dart';
import '../models/project.dart';
import '../models/task.dart';

class TimeEntryProvider with ChangeNotifier {
  final LocalStorage storage = LocalStorage('time_tracker_storage');
  static const String entriesKey = 'entries';
  static const String projectsKey = 'projects';
  static const String tasksKey = 'tasks';

  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<TaskModel> _tasks = [];

  List<TimeEntry> get entries => List.unmodifiable(_entries);
  List<Project> get projects => List.unmodifiable(_projects);
  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  final _uuid = Uuid();

  TimeEntryProvider() {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    await storage.ready;
    try {
      final rawEntries = storage.getItem(entriesKey);
      final rawProjects = storage.getItem(projectsKey);
      final rawTasks = storage.getItem(tasksKey);

      if (rawProjects != null) {
        _projects = (rawProjects as List).map((e) => Project.fromJson(Map<String, dynamic>.from(e))).toList();
      } else {
        _projects = [];
      }

      if (rawTasks != null) {
        _tasks = (rawTasks as List).map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e))).toList();
      } else {
        _tasks = [];
      }

      if (rawEntries != null) {
        _entries = (rawEntries as List).map((e) => TimeEntry.fromJson(Map<String, dynamic>.from(e))).toList();
      } else {
        _entries = [];
      }
    } catch (e) {
      // if storage corrupted, reset gracefully
      _entries = [];
      _projects = [];
      _tasks = [];
    }
    notifyListeners();
  }

  Future<void> _saveAll() async {
    await storage.ready;
    storage.setItem(entriesKey, _entries.map((e) => e.toJson()).toList());
    storage.setItem(projectsKey, _projects.map((p) => p.toJson()).toList());
    storage.setItem(tasksKey, _tasks.map((t) => t.toJson()).toList());
  }

  // Projects
  Future<void> addProject(String name, {String? colorHex}) async {
    final p = Project(id: _uuid.v4(), name: name, colorHex: colorHex);
    _projects.add(p);
    await _saveAll();
    notifyListeners();
  }

  Future<void> removeProject(String projectId) async {
    _projects.removeWhere((p) => p.id == projectId);
    _tasks.removeWhere((t) => t.projectId == projectId);
    _entries.removeWhere((e) => e.projectId == projectId);
    await _saveAll();
    notifyListeners();
  }

  // Tasks
  Future<void> addTask(String projectId, String name) async {
    final t = TaskModel(id: _uuid.v4(), projectId: projectId, name: name);
    _tasks.add(t);
    await _saveAll();
    notifyListeners();
  }

  Future<void> removeTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    _entries.removeWhere((e) => e.taskId == taskId);
    await _saveAll();
    notifyListeners();
  }

  // Entries
  Future<void> addEntry({
    required String projectId,
    String? taskId,
    required Duration duration,
    required DateTime date,
    String? notes,
  }) async {
    final projectName = _projects.firstWhereOrNull((p) => p.id == projectId)?.name;
    final taskName = _tasks.firstWhereOrNull((t) => t.id == taskId)?.name;
    final e = TimeEntry(
      id: _uuid.v4(),
      projectId: projectId,
      projectName: projectName,
      taskId: taskId,
      taskName: taskName,
      duration: duration,
      date: date,
      notes: notes,
    );
    _entries.add(e);
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _saveAll();
    notifyListeners();
  }

  // Update entry (basic)
  Future<void> updateEntry(TimeEntry updated) async {
    final idx = _entries.indexWhere((e) => e.id == updated.id);
    if (idx >= 0) {
      _entries[idx] = updated;
      await _saveAll();
      notifyListeners();
    }
  }

  // Helpers
  Map<String, List<TimeEntry>> groupedByProject() {
    return groupBy(_entries, (TimeEntry e) => e.projectId);
  }

  Duration totalDurationForProject(String projectId) {
    final list = _entries.where((e) => e.projectId == projectId);
    return list.fold(Duration.zero, (sum, e) => sum + e.duration);
  }
}
