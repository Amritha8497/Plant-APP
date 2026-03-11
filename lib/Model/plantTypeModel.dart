class PlantModel {
  int? id;
  String name;
  int growDays;

  PlantModel({
    this.id,
    required this.name,
    required this.growDays,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'growDays': growDays,
    };
  }

  factory PlantModel.fromMap(Map<String, dynamic> map) {
    return PlantModel(
      id: map['id'],
      name: map['name'],
      growDays: map['growDays'],
    );
  }
}
