import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/customer.dart';
import '../models/discount_slab.dart';
import '../models/product.dart';
import '../models/quotation.dart';
import '../utils/discount_calculator.dart';

/// Persistent SQLite storage for Transitio.
///
/// All tables are created empty — no demo data or predefined records are seeded.
class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();
  static const _dbName = 'transitio.db';
  static const _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;

    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    final db = await openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    _database = db;
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        unit TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE discount_slabs (
        id TEXT PRIMARY KEY,
        min_quantity INTEGER NOT NULL,
        max_quantity INTEGER,
        discount_percent REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        business_name TEXT NOT NULL DEFAULT '',
        phone TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL DEFAULT '',
        address TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE quotations (
        id TEXT PRIMARY KEY,
        customer_name TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE quotation_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quotation_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        unit TEXT NOT NULL,
        unit_price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        subtotal REAL NOT NULL,
        discount_percent REAL NOT NULL,
        discount_amount REAL NOT NULL,
        final_total REAL NOT NULL,
        FOREIGN KEY (quotation_id) REFERENCES quotations (id) ON DELETE CASCADE
      )
    ''');
  }

  // ---- Products ----

  Future<List<Product>> getProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'name ASC');
    return rows
        .map(
          (row) => Product(
            id: row['id'] as String,
            name: row['name'] as String,
            price: (row['price'] as num).toDouble(),
            unit: row['unit'] as String,
            description: (row['description'] as String?) ?? '',
          ),
        )
        .toList();
  }

  Future<void> insertProduct(Product product) async {
    final db = await database;
    await db.insert(
      'products',
      {
        'id': product.id,
        'name': product.name,
        'price': product.price,
        'unit': product.unit,
        'description': product.description,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateProduct(Product product) async {
    final db = await database;
    await db.update(
      'products',
      {
        'name': product.name,
        'price': product.price,
        'unit': product.unit,
        'description': product.description,
      },
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Discount Slabs ----

  Future<List<DiscountSlab>> getDiscountSlabs() async {
    final db = await database;
    final rows = await db.query('discount_slabs', orderBy: 'min_quantity ASC');
    return rows
        .map(
          (row) => DiscountSlab(
            id: row['id'] as String,
            minQuantity: row['min_quantity'] as int,
            maxQuantity: row['max_quantity'] as int?,
            discountPercent: (row['discount_percent'] as num).toDouble(),
          ),
        )
        .toList();
  }

  Future<void> insertDiscountSlab(DiscountSlab slab) async {
    final db = await database;
    await db.insert(
      'discount_slabs',
      {
        'id': slab.id,
        'min_quantity': slab.minQuantity,
        'max_quantity': slab.maxQuantity,
        'discount_percent': slab.discountPercent,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateDiscountSlab(DiscountSlab slab) async {
    final db = await database;
    await db.update(
      'discount_slabs',
      {
        'min_quantity': slab.minQuantity,
        'max_quantity': slab.maxQuantity,
        'discount_percent': slab.discountPercent,
      },
      where: 'id = ?',
      whereArgs: [slab.id],
    );
  }

  Future<void> deleteDiscountSlab(String id) async {
    final db = await database;
    await db.delete('discount_slabs', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Customers ----

  Future<List<Customer>> getCustomers() async {
    final db = await database;
    final rows = await db.query('customers', orderBy: 'name ASC');
    return rows
        .map(
          (row) => Customer(
            id: row['id'] as String,
            name: row['name'] as String,
            businessName: (row['business_name'] as String?) ?? '',
            phone: (row['phone'] as String?) ?? '',
            email: (row['email'] as String?) ?? '',
            address: (row['address'] as String?) ?? '',
          ),
        )
        .toList();
  }

  Future<void> insertCustomer(Customer customer) async {
    final db = await database;
    await db.insert(
      'customers',
      {
        'id': customer.id,
        'name': customer.name,
        'business_name': customer.businessName,
        'phone': customer.phone,
        'email': customer.email,
        'address': customer.address,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateCustomer(Customer customer) async {
    final db = await database;
    await db.update(
      'customers',
      {
        'name': customer.name,
        'business_name': customer.businessName,
        'phone': customer.phone,
        'email': customer.email,
        'address': customer.address,
      },
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<void> deleteCustomer(String id) async {
    final db = await database;
    await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Quotations ----

  Future<List<Quotation>> getQuotations() async {
    final db = await database;
    final quoteRows = await db.query('quotations', orderBy: 'created_at DESC');
    final result = <Quotation>[];

    for (final qRow in quoteRows) {
      final qId = qRow['id'] as String;
      final itemRows = await db.query(
        'quotation_items',
        where: 'quotation_id = ?',
        whereArgs: [qId],
      );

      final items = itemRows.map((row) {
        final product = Product(
          id: row['product_id'] as String,
          name: row['product_name'] as String,
          price: (row['unit_price'] as num).toDouble(),
          unit: row['unit'] as String,
        );
        final calculation = DiscountCalculationResult(
          quantity: row['quantity'] as int,
          unitPrice: (row['unit_price'] as num).toDouble(),
          subtotal: (row['subtotal'] as num).toDouble(),
          appliedSlab: null,
          discountPercent: (row['discount_percent'] as num).toDouble(),
          discountAmount: (row['discount_amount'] as num).toDouble(),
          finalTotal: (row['final_total'] as num).toDouble(),
        );
        return QuotationItem(product: product, calculation: calculation);
      }).toList();

      result.add(
        Quotation(
          id: qId,
          customerName: (qRow['customer_name'] as String?) ?? '',
          createdAt: DateTime.parse(qRow['created_at'] as String),
          items: items,
        ),
      );
    }

    return result;
  }

  Future<void> insertQuotation(Quotation quotation) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'quotations',
        {
          'id': quotation.id,
          'customer_name': quotation.customerName,
          'created_at': quotation.createdAt.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (final item in quotation.items) {
        await txn.insert('quotation_items', {
          'quotation_id': quotation.id,
          'product_id': item.product.id,
          'product_name': item.product.name,
          'unit': item.product.unit,
          'unit_price': item.product.price,
          'quantity': item.quantity,
          'subtotal': item.subtotal,
          'discount_percent': item.discountPercent,
          'discount_amount': item.discountAmount,
          'final_total': item.finalTotal,
        });
      }
    });
  }

  Future<void> deleteQuotation(String id) async {
    final db = await database;
    await db.delete('quotations', where: 'id = ?', whereArgs: [id]);
  }
}
