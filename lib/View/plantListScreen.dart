import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:plants_app/Controller/addPlantType_controller.dart';
import 'package:plants_app/Model/plantTypeModel.dart';

class PlantListScreen extends StatelessWidget {
  PlantListScreen({super.key});

  final PlantController controller = Get.find();
  final RxString searchText = ''.obs;

  static const Color primaryGreen = Color(0xFF2E8B57);
  static const Color darkGreen = Color(0xFF173B2E);
  static const Color softGreen = Color(0xFFE8F5E9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Plant Types',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: 0.3,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white.withOpacity(0.15)),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F8F5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: primaryGreen,
                    size: 20,
                  ),
                  suffixIcon: Obx(() => searchText.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded,
                              size: 18, color: Colors.grey),
                          onPressed: () => searchText.value = '',
                        )
                      : const SizedBox.shrink()),
                  hintText: 'Search plants...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                        const BorderSide(color: primaryGreen, width: 1.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  border: InputBorder.none,
                ),
                onChanged: (val) => searchText.value = val.toLowerCase(),
              ),
            ),
          ),

          // List
          Expanded(
            child: Obx(() {
              final filtered = controller.plantList.where((p) {
                return p.name.toLowerCase().contains(searchText.value);
              }).toList();

              if (filtered.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                physics: const BouncingScrollPhysics(),
                itemCount: filtered.length,
                itemBuilder: (_, index) =>
                    _buildPlantCard(context, filtered[index], index),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantCard(BuildContext context, PlantModel plant, int index) {
    // Alternate accent colors
    final colors = [
      [const Color(0xFF2E8B57), const Color(0xFF1A6640)],
      [const Color(0xFF00897B), const Color(0xFF00695C)],
      [const Color(0xFF43A047), const Color(0xFF2E7D32)],
      [const Color(0xFF558B2F), const Color(0xFF33691E)],
    ];
    final colorPair = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryGreen.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colorPair,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.local_florist_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plant.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: softGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_outlined,
                                size: 12, color: primaryGreen),
                            const SizedBox(width: 4),
                            Text(
                              '${plant.growDays} days',
                              style: const TextStyle(
                                fontSize: 11,
                                color: primaryGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _actionBtn(
                  icon: Icons.edit_rounded,
                  color: Colors.blue.shade700,
                  bgColor: Colors.blue.shade50,
                  onTap: () => _editPlantDialog(context, plant),
                ),
                const SizedBox(width: 6),
                _actionBtn(
                  icon: Icons.delete_rounded,
                  color: Colors.red.shade600,
                  bgColor: Colors.red.shade50,
                  onTap: () => _confirmDelete(context, plant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: softGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_florist_rounded,
              size: 52,
              color: primaryGreen.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No plants found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add plant types from the home screen',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, PlantModel plant) {
    Get.defaultDialog(
      title: 'Delete Plant?',
      titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      middleText: "Remove '${plant.name}' permanently?",
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        controller.deletePlant(plant.id!);
        Get.back();
      },
    );
  }

  void _editPlantDialog(BuildContext context, PlantModel plant) {
    final nameCtrl = TextEditingController(text: plant.name);
    final growCtrl = TextEditingController(text: plant.growDays.toString());

    Get.defaultDialog(
      title: 'Edit Plant',
      titleStyle: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.w700, color: darkGreen),
      content: Column(
        children: [
          TextField(
            controller: nameCtrl,
            decoration: InputDecoration(
              labelText: 'Plant Name',
              labelStyle: const TextStyle(color: primaryGreen),
              prefixIcon: const Icon(Icons.local_florist_outlined,
                  color: primaryGreen, size: 20),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: primaryGreen),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: growCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Grow Days',
              labelStyle: const TextStyle(color: primaryGreen),
              prefixIcon: const Icon(Icons.timer_outlined,
                  color: primaryGreen, size: 20),
              suffixText: 'days',
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: primaryGreen),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      textConfirm: 'Save',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: primaryGreen,
      onConfirm: () {
        controller.updatePlantData(
          plant.id!,
          nameCtrl.text,
          int.tryParse(growCtrl.text) ?? plant.growDays,
        );
        Get.back();
      },
    );
  }
}
