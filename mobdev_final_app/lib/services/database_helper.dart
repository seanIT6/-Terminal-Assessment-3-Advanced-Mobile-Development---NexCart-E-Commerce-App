import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/order_record.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'mobdev_store.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_count INTEGER NOT NULL,
  total REAL NOT NULL,
  payment_method TEXT NOT NULL,
  status TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  address TEXT,
  shipping_method TEXT,
  product_protection INTEGER DEFAULT 0,
  message_seller TEXT,
  e_receipt INTEGER DEFAULT 1,
  items_json TEXT,
  installment_months TEXT,
  subtotal REAL,
  discount REAL
)
''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE orders ADD COLUMN payment_method TEXT NOT NULL DEFAULT 'Cash on Delivery'",
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            "ALTER TABLE orders ADD COLUMN status TEXT NOT NULL DEFAULT 'to_pay'",
          );
          await db.execute('ALTER TABLE orders ADD COLUMN address TEXT');
          await db.execute('ALTER TABLE orders ADD COLUMN shipping_method TEXT');
          await db.execute(
            'ALTER TABLE orders ADD COLUMN product_protection INTEGER DEFAULT 0',
          );
          await db.execute('ALTER TABLE orders ADD COLUMN message_seller TEXT');
          await db.execute(
            'ALTER TABLE orders ADD COLUMN e_receipt INTEGER DEFAULT 1',
          );
          await db.execute('ALTER TABLE orders ADD COLUMN items_json TEXT');
          await db.execute('ALTER TABLE orders ADD COLUMN installment_months TEXT');
          await db.execute('ALTER TABLE orders ADD COLUMN subtotal REAL');
          await db.execute('ALTER TABLE orders ADD COLUMN discount REAL');
        }
      },
    );
  }

  Future<int> insertOrder(OrderRecord order) async {
    final db = await database;
    return db.insert('orders', {
      'item_count': order.itemCount,
      'total': order.total,
      'payment_method': order.paymentMethod,
      'status': order.status,
      'created_at': order.createdAt,
      'address': order.address,
      'shipping_method': order.shippingMethod,
      'product_protection': order.productProtection ? 1 : 0,
      'message_seller': order.messageSeller,
      'e_receipt': order.eReceipt ? 1 : 0,
      'items_json': order.itemsJson,
      'installment_months': order.installmentMonths,
      'subtotal': order.subtotal,
      'discount': order.discount,
    });
  }

  Future<List<OrderRecord>> getOrders() async {
    final db = await database;
    final rows = await db.query('orders', orderBy: 'created_at DESC');
    return rows.map((e) => OrderRecord.fromMap(e)).toList();
  }

  Future<List<OrderRecord>> getOrdersByStatus(String status) async {
    final db = await database;
    final rows = await db.query(
      'orders',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'created_at DESC',
    );
    return rows.map((e) => OrderRecord.fromMap(e)).toList();
  }

  Future<int> updateOrderStatus(int id, String status) async {
    final db = await database;
    return db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteOrder(int id) async {
    final db = await database;
    return db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }
}
