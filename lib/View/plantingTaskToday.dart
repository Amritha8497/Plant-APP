import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:plants_app/Model/platnigTaskMode.dart';


class PlantingTasksTodayScreen extends StatefulWidget {
  final List<PlantTaskModel> taskList;

  const PlantingTasksTodayScreen({Key? key, required this.taskList})
      : super(key: key);

  @override
  State<PlantingTasksTodayScreen> createState() =>
      _PlantingTasksTodayScreenState();
}

class _PlantingTasksTodayScreenState extends State<PlantingTasksTodayScreen> {
  DateTime today = DateTime.now();

  List<PlantTaskModel> get tasksForToday {
    return widget.taskList.where((task) {
      return task.startPlantDate.year == today.year &&
          task.startPlantDate.month == today.month &&
          task.startPlantDate.day == today.day;
    }).toList();
  }

  final Color primaryGreen = Color(0xFF4CAF50);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Planting Tasks Today"),
        backgroundColor: primaryGreen,
      ),
      body: tasksForToday.isEmpty
          ? const Center(
              child: Text(
                "No tasks scheduled for today",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: tasksForToday.length,
              itemBuilder: (context, index) {
                final task = tasksForToday[index];
                return _taskCard(task);
              },
            ),
    );
  }

  Widget _taskCard(PlantTaskModel task) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 90,
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14)),
            ),
          ),
          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.plantName,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("Order: ${task.orderId} • Qty: ${task.quantity}",
                      style: TextStyle(color: Colors.grey[700])),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.calendar_month,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        "Start: ${DateFormat('dd MMM yyyy').format(task.startPlantDate)}",
                        style:
                            TextStyle(fontSize: 13, color: Colors.grey[700]),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: task.isDone ? Colors.grey : primaryGreen,
              ),
              onPressed: () {
                setState(() {
                  task.isDone = !task.isDone;
                });
              },
              child: Text(task.isDone ? "Done ✅" : "Mark Done"),
            ),
          ),
        ],
      ),
    );
  }
}
