import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:plants_app/Model/plantTypeModel.dart';
import 'package:plants_app/Serices/plant_type_Services.dart';

class PlantController extends GetxController {
  final plantNameController = TextEditingController();
  final growDaysController = TextEditingController();

  var plantList = <PlantModel>[].obs;

  final plantService = PlantTypeService(); // DB Service

  @override
  void onInit() {
    super.onInit();
    loadPlants();
  }

  void loadPlants() async {
    final data = await plantService.getAllPlants();
    plantList.assignAll(data);
  }

  void savePlant() async {
    if (plantNameController.text.isEmpty || growDaysController.text.isEmpty) {
      // Show error message for empty fields
      Get.snackbar(
        "Missing Information",
        "Please fill in all fields",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    String plantName = plantNameController.text;

    int? growDays = int.tryParse(growDaysController.text);
    if (growDays == null) {
      Get.snackbar(
        "Invalid Input",
        "Please enter a valid number for growing days",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    await plantService.insertPlant(
      PlantModel(
        name: plantName,
        growDays: growDays,
      ),
    );

    plantNameController.clear();
    growDaysController.clear();

    loadPlants();

    // Styled success message
    Get.snackbar(
      "Success!",
      "$plantName has been added successfully",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF2E8B57), // primaryGreen
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  void deletePlant(int id) async {
    await plantService.deletePlant(id);
    loadPlants();
  }

  @override
  void onClose() {
    plantNameController.dispose();
    growDaysController.dispose();
    super.onClose();
  }

  void updatePlantData(int id, String newName, int newGrowDays) async {
    if (newName.isEmpty || newGrowDays <= 0) {
      Get.snackbar("Error", "Enter valid values");
      return;
    }

    await plantService.updatePlant(
      PlantModel(
        id: id,
        name: newName,
        growDays: newGrowDays,
      ),
    );

    loadPlants(); // refresh list

    Get.snackbar(
      "Updated",
      "$newName updated successfully",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}
