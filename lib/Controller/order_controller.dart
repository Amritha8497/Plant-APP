import 'dart:io';

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:plants_app/Controller/addPlantType_controller.dart';
import 'package:plants_app/Model/orderModel.dart';
import 'package:plants_app/Serices/localNotifictaion.dart';
import 'package:plants_app/Serices/orderServices.dart';
import 'package:share_plus/share_plus.dart';

import '../Model/plantTypeModel.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OrderController extends GetxController {
  var supplyDate = Rx<DateTime?>(null);
  var earliestStartDate = Rx<DateTime?>(null);
  RxList<Map<String, dynamic>> orderPlants = <Map<String, dynamic>>[].obs;
  var orderList = <OrderModel>[]
      .obs; // This will now represent ACTIVE (non-completed) orders
  var allOrders = <OrderModel>[].obs; // This will represent ALL orders
  var showCompletedInList = false.obs; // Toggle for the Orders List screen

  final OrderService orderService = OrderService();
  final NotificationService notificationService = NotificationService();

  PlantController get plantController {
    if (Get.isRegistered<PlantController>()) {
      return Get.find<PlantController>();
    } else {
      return Get.put(PlantController());
    }
  }

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
    loadOrders();
  }

  Future<void> _initializeNotifications() async {
    await notificationService.initialize();
  }

  void pickSupplyDate(BuildContext context) async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
      initialDate: supplyDate.value ?? today,
    );

    if (picked != null) {
      supplyDate.value = picked;
      _calculateEarliestStartDate();
    }
  }

  void addPlantToOrder() {
    final qtyController = TextEditingController();
    final selectedPlant = Rx<PlantModel?>(null);

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Add Plant",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "Plant Type",
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Obx(() => DropdownButtonFormField<PlantModel>(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                    hint: const Text("Select plant"),
                    value: selectedPlant.value,
                    items: plantController.plantList.map((plant) {
                      return DropdownMenuItem(
                        value: plant,
                        child: Text("${plant.name} (${plant.growDays} days)"),
                      );
                    }).toList(),
                    onChanged: (value) {
                      selectedPlant.value = value;
                    },
                  )),
              const SizedBox(height: 16),
              const Text(
                "Quantity",
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  hintText: "Ex: 200",
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (selectedPlant.value != null &&
                        qtyController.text.isNotEmpty) {
                      final quantity = int.tryParse(qtyController.text);
                      if (quantity == null || quantity <= 0) {
                        Get.snackbar(
                          "Error",
                          "Please enter a valid quantity",
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }

                      orderPlants.add({
                        'plant': selectedPlant.value!,
                        'quantity': quantity,
                      });

                      _calculateEarliestStartDate();
                      Get.back();
                      Get.snackbar(
                        "Success",
                        "${selectedPlant.value!.name} added to order",
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    } else {
                      Get.snackbar(
                        "Error",
                        "Please select plant and enter quantity",
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E8B57),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Add to Order",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void removePlantFromOrder(int index) {
    if (index >= 0 && index < orderPlants.length) {
      final plantName = orderPlants[index]['plant'].name;
      orderPlants.removeAt(index);
      _calculateEarliestStartDate();
      Get.snackbar(
        "Removed",
        "$plantName removed from order",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _calculateEarliestStartDate() {
    if (supplyDate.value != null && orderPlants.isNotEmpty) {
      int maxGrowDays = orderPlants
          .map((p) => (p['plant'] as PlantModel).growDays as int)
          .reduce((a, b) => a > b ? a : b);

      earliestStartDate.value = supplyDate.value!.subtract(
        Duration(days: maxGrowDays),
      );
    } else {
      earliestStartDate.value = null;
    }
  }

  void saveOrder() async {
    if (supplyDate.value == null) {
      Get.snackbar("Error", "Please select supply date");
      return;
    }

    if (orderPlants.isEmpty) {
      Get.snackbar("Error", "Please add at least one plant to the order");
      return;
    }

    // Save each plant as a separate order entry and schedule notifications
    for (var plantOrder in orderPlants) {
      final plant = plantOrder['plant'] as PlantModel;
      final quantity = plantOrder['quantity'] as int;
      final startDate = supplyDate.value!.subtract(
        Duration(days: plant.growDays),
      );

      // Insert order into database
      final orderId = await orderService.insertOrder(
        OrderModel(
          plantName: plant.name,
          qty: quantity,
          supplyDate: supplyDate.value!,
          startDate: startDate,
        ),
      );

      // Schedule notifications for this order
      if (orderId != null) {
        // Notification on start date (8 AM)
        await notificationService.scheduleStartDateReminder(
          orderId: orderId,
          plantName: plant.name,
          startDate: startDate,
          quantity: quantity,
        );

        // Notification on supply date (7 AM)
        await notificationService.scheduleSupplyDateReminder(
          orderId: orderId,
          plantName: plant.name,
          supplyDate: supplyDate.value!,
          quantity: quantity,
        );
      }
    }

    // Clear form
    orderPlants.clear();
    supplyDate.value = null;
    earliestStartDate.value = null;

    loadOrders();
    Get.back();
    Get.snackbar(
      "Success",
      "Order saved and notification scheduled! 🔔",
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void loadOrders() async {
    final orders = await orderService.getAllOrders();
    allOrders.assignAll(orders);

    // Filter ACTIVE orders for the home screen/calendar
    final activeOrders = orders.where((o) => !o.isCompleted).toList();
    orderList.assignAll(activeOrders);

    // Default filtering for the Orders List screen
    _applyFiltersToList();
  }

  // Helper to apply current filters to the filteredOrders list
  void _applyFiltersToList() {
    var filtered = allOrders.where((o) {
      // Completed filter
      if (!showCompletedInList.value && o.isCompleted) return false;

      // Date filters
      final date = o.supplyDate;
      final afterFrom = fromDate.value == null ||
          date.isAfter(fromDate.value!) ||
          date.isAtSameMomentAs(fromDate.value!);
      final beforeTo = toDate.value == null ||
          date.isBefore(toDate.value!) ||
          date.isAtSameMomentAs(toDate.value!);

      return afterFrom && beforeTo;
    }).toList();

    filteredOrders.assignAll(filtered);
  }

  // Mark order as completed
  void markOrderCompleted(int orderId, bool completed) async {
    await orderService.markCompleted(orderId, completed);
    loadOrders();
    Get.snackbar(
      completed ? "Completed" : "Reopened",
      completed ? "Order marked as completed" : "Order moved back to active",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: completed
          ? Colors.green.withOpacity(0.1)
          : Colors.blue.withOpacity(0.1),
    );
  }

  // Delete order and cancel its notifications
  void deleteOrder(int orderId) async {
    await orderService.deleteOrder(orderId);
    await notificationService.cancelNotification(orderId);
    loadOrders();
    Get.snackbar(
      "Deleted",
      "Order and reminders removed",
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    super.onClose();
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Map<DateTime, List<OrderModel>> _groupByDate(List<OrderModel> orders) {
    final map = <DateTime, List<OrderModel>>{};

    for (var o in orders) {
      final key = _dateOnly(o.startDate);
      map.putIfAbsent(key, () => []).add(o);
    }

    return map;
  }

  var filteredOrders = <OrderModel>[].obs;

  var fromDate = Rx<DateTime?>(null);
  var toDate = Rx<DateTime?>(null);
  void applyDateFilter() {
    _applyFiltersToList();
  }

  void toggleShowCompleted(bool? value) {
    showCompletedInList.value = value ?? false;
    _applyFiltersToList();
  }

  Future<String> exportOrdersAsPDF() async {
    final pdf = pw.Document();
    final dateFormat = DateFormat("dd MMM yyyy");

    pdf.addPage(
      pw.Page(
        build: (_) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Orders Report",
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  )),
              pw.SizedBox(height: 16),
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text("Plant"),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text("Qty"),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text("Start"),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text("Supply"),
                      ),
                    ],
                  ),
                  ...orderList.map((o) {
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(o.plantName),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(o.qty.toString()),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(dateFormat.format(o.startDate)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(dateFormat.format(o.supplyDate)),
                        ),
                      ],
                    );
                  }),
                ],
              )
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();

    final dir = await getApplicationDocumentsDirectory();
    final file =
        File("${dir.path}/orders_${DateTime.now().millisecondsSinceEpoch}.pdf");

    await file.writeAsBytes(bytes);

    return file.path;
  }

  Future shareOrdersPDF() async {
    final path = await exportOrdersAsPDF();
    await Share.shareXFiles([XFile(path)], text: "Plant Orders PDF");
  }
}
