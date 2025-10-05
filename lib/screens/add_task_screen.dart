import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _nameCtrl = TextEditingController();
  String? _selectedProjectId;

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TimeEntryProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Add Task")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: "Task name"),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Project"),
              value: _selectedProjectId,
              items: prov.projects
                  .map((p) =>
                      DropdownMenuItem(value: p.id, child: Text(p.name)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedProjectId = v),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                if (_nameCtrl.text.isEmpty || _selectedProjectId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter all fields")),
                  );
                  return;
                }
                prov.addTask(_nameCtrl.text, _selectedProjectId!);
                Navigator.pop(context);
              },
              child: const Text("Save Task"),
            )
          ],
        ),
      ),
    );
  }
}
