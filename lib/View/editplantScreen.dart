import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:plants_app/Controller/addPlantType_controller.dart';
import 'package:plants_app/Model/plantTypeModel.dart';

class EditPlantScreen extends StatelessWidget {
  final PlantModel plant;
  final PlantController controller = Get.find();

  EditPlantScreen({required this.plant}) {
    controller.plantNameController.text = plant.name;
    controller.growDaysController.text = plant.growDays.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Plant")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: controller.plantNameController,
              decoration: InputDecoration(labelText: "Plant Name"),
            ),

            SizedBox(height: 12),

            TextField(
              controller: controller.growDaysController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Growing Days"),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                await controller.plantService.updatePlant(
                  PlantModel(
                    id: plant.id,
                    name: controller.plantNameController.text,
                    growDays:
                        int.parse(controller.growDaysController.text),
                  ),
                );

                controller.loadPlants();
                Get.back();
              },
              child: Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}
