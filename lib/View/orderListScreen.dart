import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:plants_app/Controller/order_controller.dart';
import 'package:plants_app/Model/orderModel.dart';

class OrdersListScreen extends StatelessWidget {
  OrdersListScreen({super.key});

  final OrderController controller = Get.put(OrderController());

  static const Color primaryGreen = Color(0xFF2E8B57);
  static const Color darkGreen = Color(0xFF173B2E);
  static const Color softGreen = Color(0xFFE8F5E9);

  @override
  Widget build(BuildContext context) {
    // No need to manually assign, Obx handles refresh when loadOrders is called.

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        title: const Text(
          'All Orders',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_rounded),
            tooltip: 'Filter',
            onPressed: () => _openFilterDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share',
            onPressed: () => controller.shareOrdersPDF(),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.15),
          ),
        ),
      ),
      body: Obx(() {
        final orders = controller.filteredOrders;

        if (controller.orderList.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          children: [
            // Summary strip
            _buildSummaryStrip(orders.length),

            // List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                physics: const BouncingScrollPhysics(),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  return _buildOrderCard(context, orders[index], index);
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSummaryStrip(int count) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.inventory_2_outlined,
                    size: 14, color: primaryGreen),
                const SizedBox(width: 5),
                Text(
                  '$count order${count != 1 ? 's' : ''}',
                  style: const TextStyle(
                    color: primaryGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Obx(() {
            final isFiltered = controller.fromDate.value != null ||
                controller.toDate.value != null ||
                controller.showCompletedInList.value;

            if (isFiltered) {
              return GestureDetector(
                onTap: () {
                  controller.fromDate.value = null;
                  controller.toDate.value = null;
                  controller.showCompletedInList.value = false;
                  controller.applyDateFilter();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.filter_alt, size: 13, color: Colors.orange),
                      SizedBox(width: 4),
                      Text(
                        'Filtered  ✕',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox();
          }),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order, int index) {
    final growDays = order.supplyDate.difference(order.startDate).inDays;
    final daysLeft = order.supplyDate.difference(DateTime.now()).inDays;
    final isUrgent = daysLeft <= 3;
    final isOverdue = daysLeft < 0;

    Color statusColor = order.isCompleted
        ? Colors.grey
        : isOverdue
            ? Colors.red
            : isUrgent
                ? Colors.orange
                : primaryGreen;

    String statusLabel = order.isCompleted
        ? 'Completed'
        : isOverdue
            ? 'Overdue'
            : '$daysLeft day${daysLeft == 1 ? '' : 's'} left';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: order.isCompleted ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: order.isCompleted
              ? Colors.grey.withOpacity(0.2)
              : isOverdue
                  ? Colors.red.withOpacity(0.25)
                  : isUrgent
                      ? Colors.orange.withOpacity(0.25)
                      : primaryGreen.withOpacity(0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: order.isCompleted
                ? Colors.transparent
                : primaryGreen.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Plant icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primaryGreen.withOpacity(0.9),
                        const Color(0xFF1A6640),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_florist_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),

                // Plant info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.plantName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: order.isCompleted ? Colors.grey : darkGreen,
                          decoration: order.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Qty: ${order.qty}  •  $growDays day grow',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // Actions row
                Row(
                  children: [
                    // Done Button
                    GestureDetector(
                      onTap: () {
                        if (!order.isCompleted) {
                          _showCompleteConfirmation(context, order);
                        } else {
                          controller.markOrderCompleted(order.id!, false);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: order.isCompleted
                              ? Colors.green.withOpacity(0.1)
                              : Colors.grey.withAlpha(20),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: order.isCompleted
                                ? Colors.green.withOpacity(0.3)
                                : Colors.grey.withOpacity(0.1),
                          ),
                        ),
                        child: Icon(
                          order.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 20,
                          color: order.isCompleted ? Colors.green : Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 14),
            Divider(color: Colors.grey.shade100, height: 1),
            const SizedBox(height: 12),

            // Date row
            Row(
              children: [
                _dateDetail(
                  icon: Icons.play_circle_outline_rounded,
                  label: 'Start Date',
                  value: DateFormat('dd MMM yyyy').format(order.startDate),
                  color: primaryGreen,
                ),
                Container(
                  width: 1,
                  height: 34,
                  color: Colors.grey.shade100,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                _dateDetail(
                  icon: Icons.local_shipping_outlined,
                  label: 'Supply Date',
                  value: DateFormat('dd MMM yyyy').format(order.supplyDate),
                  color: statusColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateDetail({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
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
              Icons.inventory_2_outlined,
              size: 52,
              color: primaryGreen.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No orders yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add your first order from the home screen',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _openFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.filter_alt,
                        color: primaryGreen, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Filter by Date',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: darkGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildDatePick('From Date', controller.fromDate),
              const SizedBox(height: 12),
              _buildDatePick('To Date', controller.toDate),
              const SizedBox(height: 16),

              // Completed filter
              Obx(() => Row(
                    children: [
                      Checkbox(
                        value: controller.showCompletedInList.value,
                        onChanged: (val) => controller.toggleShowCompleted(val),
                        activeColor: primaryGreen,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                      ),
                      const Text(
                        'Show Completed Orders',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: darkGreen,
                        ),
                      ),
                    ],
                  )),

              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        controller.fromDate.value = null;
                        controller.toDate.value = null;
                        controller.applyDateFilter();
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade600,
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.applyDateFilter();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Apply',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCompleteConfirmation(BuildContext context, OrderModel order) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_outline_rounded,
                    color: Colors.orange, size: 40),
              ),
              const SizedBox(height: 20),
              const Text(
                'Mark Completed?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Are you sure you want to mark "${order.plantName}" as completed? It will be moved to the completed list and hidden from the schedule.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.markOrderCompleted(order.id!, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Confirm',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePick(String label, Rx<DateTime?> date) {
    return Obx(() => GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: Get.context!,
              firstDate: DateTime(2020),
              lastDate: DateTime(2035),
              initialDate: date.value ?? DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: primaryGreen,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) date.value = picked;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: date.value != null
                  ? primaryGreen.withOpacity(0.05)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: date.value != null
                    ? primaryGreen.withOpacity(0.3)
                    : Colors.grey.shade200,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 16,
                  color:
                      date.value != null ? primaryGreen : Colors.grey.shade400,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    date.value == null
                        ? label
                        : DateFormat('dd MMM yyyy').format(date.value!),
                    style: TextStyle(
                      color:
                          date.value != null ? darkGreen : Colors.grey.shade400,
                      fontWeight: date.value != null
                          ? FontWeight.w600
                          : FontWeight.w400,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (date.value != null)
                  GestureDetector(
                    onTap: () => date.value = null,
                    child: Icon(Icons.close,
                        size: 16, color: Colors.grey.shade400),
                  ),
              ],
            ),
          ),
        ));
  }

  String _fmt(DateTime date) => DateFormat('dd MMM yyyy').format(date);
}
