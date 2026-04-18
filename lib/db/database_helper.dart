import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _db;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'orders.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name TEXT NOT NULL,
            product_name TEXT NOT NULL,
            size TEXT DEFAULT '',
            quantity INTEGER DEFAULT 1,
            price REAL DEFAULT 0,
            order_status TEXT DEFAULT 'pending',
            payment_status TEXT DEFAULT 'pending',
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');
        for (final p in [
          'Shoes',
          'Kurti',
          'Hoodie',
          'Shirt',
          'Jeans',
          'Bag',
          'Shalwar Kameez'
        ]) {
          await db.insert('products', {'name': p});
        }
      },
    );
  }

  Future<int> insertOrder(Order order) async {
    final db = await database;
    return db.insert('orders', order.toMap()..remove('id'));
  }

  Future<List<Order>> getAllOrders() async {
    final db = await database;
    final rows = await db.query('orders', orderBy: 'created_at DESC');
    return rows.map(Order.fromMap).toList();
  }

  Future<List<Order>> getFilteredOrders({
    String? orderStatus,
    String? paymentStatus,
    String? search,
  }) async {
    final db = await database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (orderStatus != null) {
      conditions.add('order_status = ?');
      args.add(orderStatus);
    }
    if (paymentStatus != null) {
      conditions.add('payment_status = ?');
      args.add(paymentStatus);
    }
    if (search != null && search.isNotEmpty) {
      conditions.add('(customer_name LIKE ? OR product_name LIKE ?)');
      args.addAll(['%$search%', '%$search%']);
    }

    final where = conditions.isEmpty ? null : conditions.join(' AND ');
    final rows = await db.query(
      'orders',
      where: where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
    );
    return rows.map(Order.fromMap).toList();
  }

  Future<int> updateOrder(Order order) async {
    final db = await database;
    return db.update('orders', order.toMap(),
        where: 'id = ?', whereArgs: [order.id]);
  }

  Future<int> deleteOrder(int id) async {
    final db = await database;
    return db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>> getStats() async {
    try {
      final db = await database;

      final total = Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM orders')) ??
          0;

      final orderPending = Sqflite.firstIntValue(await db.rawQuery(
              "SELECT COUNT(*) FROM orders WHERE order_status='pending'")) ??
          0;

      final payPending = Sqflite.firstIntValue(await db.rawQuery(
              "SELECT COUNT(*) FROM orders WHERE payment_status='pending'")) ??
          0;

      final collectedResult = await db.rawQuery(
          "SELECT COALESCE(SUM(CAST(price AS REAL) * CAST(quantity AS INTEGER)), 0.0) as total FROM orders WHERE payment_status='received'");
      final pendingResult = await db.rawQuery(
          "SELECT COALESCE(SUM(CAST(price AS REAL) * CAST(quantity AS INTEGER)), 0.0) as total FROM orders WHERE payment_status='pending'");

      final collected =
          (collectedResult.first['total'] as num?)?.toDouble() ?? 0.0;
      final pendingAmount =
          (pendingResult.first['total'] as num?)?.toDouble() ?? 0.0;

      return {
        'total': total,
        'orderPending': orderPending,
        'payPending': payPending,
        'collected': collected,
        'pendingAmount': pendingAmount,
      };
    } catch (e) {
      debugPrint('Stats error: $e');
      return {
        'total': 0,
        'orderPending': 0,
        'payPending': 0,
        'collected': 0.0,
        'pendingAmount': 0.0,
      };
    }
  }

  Future<int> insertProduct(String name) async {
    final db = await database;
    return db.insert('products', {'name': name},
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'name ASC');
    return rows.map(Product.fromMap).toList();
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
