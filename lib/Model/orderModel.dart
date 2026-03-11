class OrderModel {
  int? id;
  String plantName;
  int qty;
  DateTime supplyDate;
  DateTime startDate;
  bool isCompleted;

  OrderModel({
    this.id,
    required this.plantName,
    required this.qty,
    required this.supplyDate,
    required this.startDate,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plantName': plantName,
      'qty': qty,
      'supplyDate': supplyDate.toIso8601String(),
      'startDate': startDate.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'],
      plantName: map['plantName'],
      qty: map['qty'],
      supplyDate: DateTime.parse(map['supplyDate']),
      startDate: DateTime.parse(map['startDate']),
      isCompleted: (map['isCompleted'] ?? 0) == 1,
    );
  }
}
