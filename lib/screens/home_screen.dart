import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';
import '../models/time_entry.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TimeEntryProvider>(context);
    final grouped = prov.groupedByProject();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/projects'),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 118, 179, 230),
              ),
              child: Center(
                child: Text(
                  'Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text('Project'),
              onTap: () {
                Navigator.pop(context);
                // navigate to Project screen here
              },
            ),
            ListTile(
              leading: const Icon(Icons.task),
              title: const Text('Task'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  '/tasks',
                ); // يفتح شاشة إدارة الـ Tasks
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () =>Navigator.pushNamed(context, '/addTask') // ✅
        //  Navigator.pushNamed(context, '/add'),
      ),
      body:
          prov.entries.isEmpty
              ? const Center(
                child: Text('No time entries yet. Tap + to add one.'),
              )
              : ListView(
                children:
                    grouped.entries.map((kv) {
                      final projectId = kv.key;
                      final entries = kv.value;
                      final projectName =
                          entries.first.projectName ?? 'Unnamed project';
                      final total = entries.fold(
                        Duration.zero,
                        (s, e) => s + e.duration,
                      );
                      final hours = total.inHours;
                      final minutes = total.inMinutes.remainder(60);

                      return ExpansionTile(
                        title: Text('$projectName — ${hours}h ${minutes}m'),
                        children:
                            entries.map((e) => _EntryTile(entry: e)).toList(),
                      );
                    }).toList(),
              ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final TimeEntry entry;
  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context, listen: false);
    return ListTile(
      title: Text('${entry.taskName ?? "Task"} — ${entry.formattedDuration}'),
      subtitle: Text(
        '${entry.formattedDate}${entry.notes != null ? ' • ${entry.notes}' : ''}',
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete),
        onPressed: () => provider.deleteEntry(entry.id),
      ),
    );
  }
}
