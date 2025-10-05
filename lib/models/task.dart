class TaskModel {
  String id;
  String projectId;
  String name;

  TaskModel({required this.id, required this.projectId, required this.name});

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        name: json['name'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'name': name,
      };
}
