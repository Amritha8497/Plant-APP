import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart';

import 'package:plants_app/Controller/addPlantType_controller.dart';
import 'package:plants_app/Controller/order_controller.dart';
import 'package:plants_app/View/addOrder.dart';
import 'package:plants_app/View/addPlanTypes.dart';
import 'package:plants_app/View/calendarScreen.dart';
import 'package:plants_app/View/orderListScreen.dart';
import 'package:plants_app/View/plantListScreen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final OrderController controller = Get.put(OrderController());
    const primaryGreen = Color(0xFF2E8B57);
    const darkGreen = Color(0xFF173B2E);
    const lightGreen = Color(0xFFE8F5E9);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      drawer: _buildDrawer(primaryGreen, darkGreen),
      appBar: _buildAppBar(primaryGreen, darkGreen),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Header ──────────────────────────────────────
            _buildHeroHeader(primaryGreen, darkGreen, lightGreen, controller),

            // ── Quick Actions ────────────────────────────────────
            _buildSectionTitle(darkGreen, 'Quick Actions', Icons.bolt_rounded),
            _buildQuickActions(context, controller, primaryGreen, darkGreen),

            // ── Calendar Section ─────────────────────────────────
            _buildSectionTitle(
                darkGreen, 'Schedule', Icons.calendar_month_rounded),
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: primaryGreen.withOpacity(0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CalendarView(
                        orders: controller.orderList.toList(),
                      ),
                    ),
                  ),
                )),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  /// ── Hero / Stats Header ──────────────────────────────────────────────────
  Widget _buildHeroHeader(
    Color primaryGreen,
    Color darkGreen,
    Color lightGreen,
    OrderController controller,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryGreen, const Color(0xFF1A6640)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.grass, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back! 🌱',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Thalir Kart',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Obx(() {
            final count = controller.orderList.length;
            final today = DateTime.now();
            final todayOrders = controller.orderList
                .where((o) =>
                    o.startDate.year == today.year &&
                    o.startDate.month == today.month &&
                    o.startDate.day == today.day)
                .length;

            return Row(
              children: [
                _statTile(
                    'Total Orders', '$count', Icons.shopping_bag_outlined),
                const SizedBox(width: 12),
                _statTile('Today', '$todayOrders', Icons.today_outlined),
                const SizedBox(width: 12),
                _statTile(
                  'This Month',
                  '${controller.orderList.where((o) => o.startDate.month == today.month && o.startDate.year == today.year).length}',
                  Icons.calendar_view_month_outlined,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _statTile(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ── Section Title ───────────────────────────────────────────────────────
  Widget _buildSectionTitle(Color darkGreen, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF2E8B57).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF2E8B57), size: 18),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  /// ── Quick Actions Grid ──────────────────────────────────────────────────
  Widget _buildQuickActions(
    BuildContext context,
    OrderController controller,
    Color primaryGreen,
    Color darkGreen,
  ) {
    final actions = [
      _ActionItem(
        label: 'Add Order',
        icon: Icons.add_shopping_cart_rounded,
        gradient: [const Color(0xFF2E8B57), const Color(0xFF1A6640)],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddOrderScreen()),
        ),
      ),
      _ActionItem(
        label: 'View Orders',
        icon: Icons.list_alt_rounded,
        gradient: [const Color(0xFF00897B), const Color(0xFF00695C)],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => OrdersListScreen()),
        ),
      ),
      _ActionItem(
        label: 'Add Plant',
        icon: Icons.local_florist_rounded,
        gradient: [const Color(0xFF43A047), const Color(0xFF2E7D32)],
        onTap: () {
          Get.put(PlantController());
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddPlantTypesScreen()),
          );
        },
      ),
      _ActionItem(
        label: 'Plant List',
        icon: Icons.yard_rounded,
        gradient: [const Color(0xFF558B2F), const Color(0xFF33691E)],
        onTap: () {
          Get.put(PlantController());
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PlantListScreen()),
          );
        },
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.8,
        children: actions.map((a) => _buildActionCard(a)).toList(),
      ),
    );
  }

  Widget _buildActionCard(_ActionItem action) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: action.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: action.gradient.first.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circle
            Positioned(
              right: -14,
              top: -14,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(action.icon, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      action.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ── AppBar ──────────────────────────────────────────────────────────────
  AppBar _buildAppBar(Color primaryGreen, Color darkGreen) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black12,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.eco, color: primaryGreen, size: 22),
          ),
          const SizedBox(width: 10),
          Text(
            'Thalir Kart',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: darkGreen,
              fontSize: 18,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
      iconTheme: IconThemeData(color: darkGreen),
    );
  }

  /// ── Drawer ──────────────────────────────────────────────────────────────
  Widget _buildDrawer(Color primaryGreen, Color darkGreen) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryGreen, const Color(0xFF1A6640)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.grass, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Thalir Kart',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Plant Supply Manager',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _drawerTile(
            icon: Icons.share_rounded,
            label: 'Share Data',
            color: primaryGreen,
            onTap: () async {
              String dbFilePath =
                  join(await getDatabasesPath(), 'thalirkart.db');
              File file = File(dbFilePath);
              if (file.existsSync()) {
                Share.shareFiles([dbFilePath], text: 'Sharing database file');
              }
            },
          ),
          const Divider(indent: 16, endIndent: 16),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Thalir Kart v1.0',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  void shareDBFile(String filePath) {
    File file = File(filePath);
    if (file.existsSync()) {
      Share.shareFiles([filePath], text: 'Sharing .db3 file');
    } else {
      print('File not found');
    }
  }
}

class _ActionItem {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;
  const _ActionItem({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });
}
