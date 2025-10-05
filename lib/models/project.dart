class Project {
  String id;
  String name;
  String? colorHex;

  Project({required this.id, required this.name, this.colorHex});

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        name: json['name'] as String,
        colorHex: json['colorHex'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorHex': colorHex,
      };
}
