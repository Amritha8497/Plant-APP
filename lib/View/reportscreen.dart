// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:plants_app/Model/orderModel.dart';


// class ReportScreen extends StatefulWidget {
//   final List<OrderModel> orders;
//   const ReportScreen({Key? key, required this.orders}) : super(key: key);

//   @override
//   State<ReportScreen> createState() => _ReportScreenState();
// }

// class _ReportScreenState extends State<ReportScreen> {
//   DateTimeRange? selectedRange;
//   String searchText = "";

//   List<OrderModel> get filteredOrders {
//     // filter by search text
//     List<OrderModel> list = widget.orders.where((order) {
//       return order.plantName.toLowerCase().contains(searchText.toLowerCase()) ||
//              order.orderId.toLowerCase().contains(searchText.toLowerCase());
//     }).toList();

//     // filter by date range if selected
//     if (selectedRange != null) {
//       list = list.where((order) {
//         return order.supplyDate.isAfter(selectedRange!.start.subtract(const Duration(days: 1))) &&
//                order.supplyDate.isBefore(selectedRange!.end.add(const Duration(days: 1)));
//       }).toList();
//     }

//     // Sort by supply date (ascending)
//     list.sort((a, b) => a.supplyDate.compareTo(b.supplyDate));
//     return list;
//   }

//   Future<void> pickDateRange() async {
//     final now = DateTime.now();
//     DateTimeRange? picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(now.year - 3),
//       lastDate: DateTime(now.year + 3),
//       initialDateRange: selectedRange ??
//           DateTimeRange(start: now.subtract(Duration(days: 7)), end: now),
//     );
//     if (picked != null) {
//       setState(() => selectedRange = picked);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     const primaryColor = Color(0xFF0A57A4);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Report"),
//         backgroundColor: primaryColor,
//       ),
//       body: Column(
//         children: [
//           // Search Box
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: TextField(
//               decoration: const InputDecoration(
//                 prefixIcon: Icon(Icons.search),
//                 hintText: "Search by Plant or Order ID",
//                 border: OutlineInputBorder(),
//               ),
//               onChanged: (value) => setState(() => searchText = value),
//             ),
//           ),

//           // Date Range Filter Button
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             child: ElevatedButton.icon(
//               onPressed: pickDateRange,
//               icon: const Icon(Icons.date_range),
//               label: Text(selectedRange == null
//                   ? "Filter by Date Range"
//                   : "${DateFormat('dd MMM').format(selectedRange!.start)} → ${DateFormat('dd MMM').format(selectedRange!.end)}"),
//               style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
//             ),
//           ),

//           const SizedBox(height: 10),

//           // Report List
//           Expanded(
//             child: filteredOrders.isEmpty
//                 ? const Center(
//                     child: Text("No records found",
//                         style: TextStyle(color: Colors.grey)),
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.all(12),
//                     itemCount: filteredOrders.length,
//                     itemBuilder: (context, index) {
//                       final order = filteredOrders[index];
//                       return Card(
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10)),
//                         child: ListTile(
//                           title: Text(order.plantName,
//                               style:
//                                   const TextStyle(fontWeight: FontWeight.bold)),
//                           subtitle: Text(
//                               "Order: ${order.orderId}  • Qty: ${order.quantity}"),
//                           trailing: Text(
//                             DateFormat('dd MMM yyyy').format(order.supplyDate),
//                             style: const TextStyle(color: Colors.grey),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }
