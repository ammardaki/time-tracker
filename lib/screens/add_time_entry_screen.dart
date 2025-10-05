import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  String? _selectedProjectId;
  String? _selectedTaskId;
  final _notesCtrl = TextEditingController();
  Duration _duration = const Duration(hours: 0, minutes: 30);
  DateTime _date = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TimeEntryProvider>(context);
    final projects = prov.projects;
    final tasks = prov.tasks.where((t) => t.name == _selectedProjectId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Time Entry')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Project'),
              items: projects.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
              value: _selectedProjectId,
              onChanged: (v) => setState(() {
                _selectedProjectId = v;
                _selectedTaskId = null;
              }),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Task (optional)'),
              items: tasks.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
              value: _selectedTaskId,
              onChanged: (v) => setState(() => _selectedTaskId = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Duration:'),
                const SizedBox(width: 12),
                Text('${_duration.inHours}h ${_duration.inMinutes.remainder(60)}m'),
                const Spacer(),
                ElevatedButton(
                  onPressed: () async {
                    final result = await showDialog<Duration>(
                      context: context,
                      builder: (_) => DurationPickerDialog(initial: _duration),
                    );
                    if (result != null) setState(() => _duration = result);
                  },
                  child: const Text('Pick'),
                )
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Date:'),
                const SizedBox(width: 12),
                Text('${_date.toLocal().toIso8601String().split('T').first}'),
                const Spacer(),
                ElevatedButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setState(() => _date = d);
                    },
                    child: const Text('Pick')),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () async {
                if (_selectedProjectId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please pick a project')));
                  return;
                }
                await prov.addEntry(
                  projectId: _selectedProjectId!,
                  taskId: _selectedTaskId,
                  duration: _duration,
                  date: _date,
                  notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
                );
                Navigator.pop(context);
              },
              child: const Text('Save Entry'),
            )
          ],
        ),
      ),
    );
  }
}

// A small dialog to pick hours & minutes
class DurationPickerDialog extends StatefulWidget {
  final Duration initial;
  const DurationPickerDialog({required this.initial, super.key});

  @override
  State<DurationPickerDialog> createState() => _DurationPickerDialogState();
}

class _DurationPickerDialogState extends State<DurationPickerDialog> {
  late int hours;
  late int minutes;

  @override
  void initState() {
    super.initState();
    hours = widget.initial.inHours;
    minutes = widget.initial.inMinutes.remainder(60);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pick duration'),
      content: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Hours'),
                NumberPicker(
                  value: hours,
                  min: 0,
                  max: 23,
                  onChanged: (v) => setState(() => hours = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Minutes'),
                NumberPicker(
                  value: minutes,
                  min: 0,
                  max: 59,
                  step: 5,
                  onChanged: (v) => setState(() => minutes = v),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(context, Duration(hours: hours, minutes: minutes)),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

// Simple number picker inline — minimal impl to avoid extra packages
class NumberPicker extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  const NumberPicker({
    required this.value,
    required this.min,
    required this.max,
    this.step = 1,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: value - step >= min ? () => onChanged(value - step) : null,
        ),
        Text(value.toString()),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: value + step <= max ? () => onChanged(value + step) : null,
        ),
      ],
    );
  }
  
}



class TaskManagementScreen extends StatelessWidget {
  const TaskManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TimeEntryProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Manage Tasks")),
      body: prov.tasks.isEmpty
          ? const Center(child: Text("No tasks yet"))
          : ListView.builder(
              itemCount: prov.tasks.length,
              itemBuilder: (context, index) {
                final task = prov.tasks[index];
                return ListTile(
                  title: Text(task.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _confirmDelete(context, () {
                        prov.removeTask(task.id);
                      });
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTaskDialog(context, prov); // 👈 يفتح مربع حوار لإضافة تاسك
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  /// مربع حوار لتأكيد الحذف
  Future<void> _confirmDelete(
      BuildContext context, VoidCallback onConfirm) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this task?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true) {
      onConfirm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Task deleted")),
      );
    }
  }

  /// مربع حوار لإضافة Task (بدون بروجيكت)
  void _showAddTaskDialog(BuildContext context, TimeEntryProvider prov) {
    String taskName = "";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Task"),
          content: TextField(
            decoration: const InputDecoration(labelText: "Task name"),
            onChanged: (v) => taskName = v,
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Add"),
              onPressed: () {
                if (taskName.isNotEmpty) {
                  prov.addTask(taskName, ""); // نرسل بس الاسم
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Task added")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }
}
