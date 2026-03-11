class PlantTaskModel {
  String plantName;
  String orderId;
  int quantity;
  DateTime startPlantDate;
  bool isDone;

  PlantTaskModel({
    required this.plantName,
    required this.orderId,
    required this.quantity,
    required this.startPlantDate,
    this.isDone = false,
  });
}
List<PlantTaskModel> demoPlantTasks = [
  PlantTaskModel(
    plantName: "Tomato",
    orderId: "ORD001",
    quantity: 200,
    startPlantDate: DateTime.now(),
  ),
  PlantTaskModel(
    plantName: "Coconut",
    orderId: "ORD002",
    quantity: 50,
    startPlantDate: DateTime.now(),
  ),
  PlantTaskModel(
    plantName: "Banana",
    orderId: "ORD003",
    quantity: 120,
    startPlantDate: DateTime.now().add(const Duration(days: 1)),
  ),
];
