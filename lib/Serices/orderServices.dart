import 'package:plants_app/Model/orderModel.dart';
import 'package:plants_app/Serices/db_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class OrderService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'orders.db');
    return await openDatabase(
      path,
      version: 2, // bumped from 1 → 2 to add isCompleted column
      onCreate: (db, version) {
        return db.execute(
          '''
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plantName TEXT,
            qty INTEGER,
            supplyDate TEXT,
            startDate TEXT,
            isCompleted INTEGER DEFAULT 0
          )
          ''',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Add the isCompleted column to existing databases
          await db.execute(
            'ALTER TABLE orders ADD COLUMN isCompleted INTEGER DEFAULT 0',
          );
        }
      },
    );
  }

  // Insert order and return the ID
  Future<int?> insertOrder(OrderModel order) async {
    final db = await database;
    final id = await db.insert(
      'orders',
      order.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return id;
  }

  // Get all orders
  Future<List<OrderModel>> getAllOrders() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('orders');
    return List.generate(maps.length, (i) => OrderModel.fromMap(maps[i]));
  }

  // Delete order by ID
  Future<void> deleteOrder(int id) async {
    final db = await database;
    await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Update order
  Future<void> updateOrder(OrderModel order) async {
    final db = await database;
    await db.update(
      'orders',
      order.toMap(),
      where: 'id = ?',
      whereArgs: [order.id],
    );
  }

  // Mark order as completed (or undo)
  Future<void> markCompleted(int id, bool completed) async {
    final db = await database;
    await db.update(
      'orders',
      {'isCompleted': completed ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get orders by date range
  Future<List<OrderModel>> getOrdersByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'startDate >= ? AND startDate <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
    );
    return List.generate(maps.length, (i) => OrderModel.fromMap(maps[i]));
  }
}
