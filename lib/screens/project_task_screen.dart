import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/time_entry_provider.dart';

class ProjectTaskScreen extends StatefulWidget {
  const ProjectTaskScreen({super.key});

  @override
  State<ProjectTaskScreen> createState() => _ProjectTaskScreenState();
}

class _ProjectTaskScreenState extends State<ProjectTaskScreen> {
  final _projectController = TextEditingController();
  final _taskController = TextEditingController();
  String? _selectedProjectForTask;

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TimeEntryProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Projects & Tasks')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Add project
            TextField(
              controller: _projectController,
              decoration: const InputDecoration(labelText: 'New project name'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = _projectController.text.trim();
                if (name.isEmpty) return;
                await prov.addProject(name);
                _projectController.clear();
              },
              child: const Text('Add Project'),
            ),
            const Divider(),
            // Add task
            DropdownButtonFormField<String>(
              value: _selectedProjectForTask,
              items: prov.projects.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
              onChanged: (v) => setState(() => _selectedProjectForTask = v),
              decoration: const InputDecoration(labelText: 'Project for task'),
            ),
            TextField(
              controller: _taskController,
              decoration: const InputDecoration(labelText: 'New task name'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = _taskController.text.trim();
                if (name.isEmpty || _selectedProjectForTask == null) return;
                await prov.addTask(_selectedProjectForTask!, name);
                _taskController.clear();
              },
              child: const Text('Add Task'),
            ),
            const Divider(),
            // List projects
            Expanded(
              child: ListView(
                children: prov.projects.map((p) {
                  final projectTasks = prov.tasks.where((t) => t.projectId == p.id).toList();
                  return Card(
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: projectTasks.map((t) => Text('- ${t.name}')).toList(),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => prov.removeProject(p.id),
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
          ],
        ),
      ),
    );
  }
}
