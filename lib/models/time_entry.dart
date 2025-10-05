import 'package:intl/intl.dart';

class TimeEntry {
  String id;
  String projectId;
  String? projectName; // convenience
  String? taskId;
  String? taskName;
  Duration duration;
  DateTime date;
  String? notes;

  TimeEntry({
    required this.id,
    required this.projectId,
    this.projectName,
    this.taskId,
    this.taskName,
    required this.duration,
    required this.date,
    this.notes,
  });

  factory TimeEntry.fromJson(Map<String, dynamic> json) => TimeEntry(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        projectName: json['projectName'] as String?,
        taskId: json['taskId'] as String?,
        taskName: json['taskName'] as String?,
        duration: Duration(seconds: json['durationSeconds'] as int),
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'projectName': projectName,
        'taskId': taskId,
        'taskName': taskName,
        'durationSeconds': duration.inSeconds,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  String get formattedDate => DateFormat.yMMMd().format(date);

  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }
}
