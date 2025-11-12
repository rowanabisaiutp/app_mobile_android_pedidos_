import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/cash_register.dart';
import '../models/cash_closing.dart';
import '../models/category.dart';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app_productos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Agregar tablas nuevas en versión 2
      await db.execute('''
        CREATE TABLE IF NOT EXISTS cash_registers (
          id TEXT PRIMARY KEY,
          initialAmount REAL NOT NULL,
          openedAt TEXT NOT NULL,
          closedAt TEXT,
          finalAmount REAL,
          isOpen INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS cash_closings (
          id TEXT PRIMARY KEY,
          date TEXT NOT NULL,
          initialAmount REAL NOT NULL,
          finalAmount REAL NOT NULL,
          sales REAL NOT NULL,
          expectedAmount REAL NOT NULL,
          difference REAL NOT NULL,
          totalOrders INTEGER NOT NULL
        )
      ''');
    }
    
    if (oldVersion < 3) {
      // Add categories table for version 3
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          color TEXT NOT NULL,
          description TEXT,
          createdAt TEXT NOT NULL
        )
      ''');
      // Also update products table to use categoryId
      try {
        await db.execute('ALTER TABLE products ADD COLUMN categoryId TEXT');
      } catch (e) {
        print('⚠️ La columna categoryId ya existe o error: $e');
      }
    }
    
    if (oldVersion < 4) {
      // Add deliveryTime to orders table for version 4
      try {
        await db.execute('ALTER TABLE orders ADD COLUMN deliveryTime TEXT');
      } catch (e) {
        print('⚠️ La columna deliveryTime ya existe o error: $e');
      }
    }
    
    if (oldVersion < 5) {
      // Add archived orders tables for version 5
      await db.execute('''
        CREATE TABLE IF NOT EXISTS archived_orders (
          id TEXT PRIMARY KEY,
          closingId TEXT NOT NULL,
          customerId TEXT NOT NULL,
          customerName TEXT NOT NULL,
          customerPhone TEXT,
          customerEmail TEXT,
          customerAddress TEXT,
          createdAt TEXT NOT NULL,
          status TEXT NOT NULL,
          notes TEXT,
          deliveryTime TEXT,
          FOREIGN KEY (closingId) REFERENCES cash_closings (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS archived_order_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          archivedOrderId TEXT NOT NULL,
          productId TEXT NOT NULL,
          productName TEXT NOT NULL,
          productPrice REAL NOT NULL,
          productEmoji TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          discount REAL,
          FOREIGN KEY (archivedOrderId) REFERENCES archived_orders (id)
        )
      ''');
    }
    
    if (oldVersion < 6) {
      // Add users table for version 6
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          role TEXT NOT NULL
        )
      ''');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabla de usuarios
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // Tabla de categorías
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color TEXT NOT NULL,
        description TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Tabla de caja
    await db.execute('''
      CREATE TABLE cash_registers (
        id TEXT PRIMARY KEY,
        initialAmount REAL NOT NULL,
        openedAt TEXT NOT NULL,
        closedAt TEXT,
        finalAmount REAL,
        isOpen INTEGER NOT NULL
      )
    ''');

    // Tabla de historial de cortes de caja
    await db.execute('''
      CREATE TABLE cash_closings (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        initialAmount REAL NOT NULL,
        finalAmount REAL NOT NULL,
        sales REAL NOT NULL,
        expectedAmount REAL NOT NULL,
        difference REAL NOT NULL,
        totalOrders INTEGER NOT NULL
      )
    ''');

    // Tabla de productos
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        description TEXT,
        categoryId TEXT,
        imageUrl TEXT,
        emoji TEXT NOT NULL
      )
    ''');

    // Tabla de clientes
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        address TEXT
      )
    ''');

    // Tabla de pedidos
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        customerId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        deliveryTime TEXT,
        FOREIGN KEY (customerId) REFERENCES customers (id)
      )
    ''');

    // Tabla de items de pedidos
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId TEXT NOT NULL,
        productId TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        discount REAL,
        FOREIGN KEY (orderId) REFERENCES orders (id),
        FOREIGN KEY (productId) REFERENCES products (id)
      )
    ''');

    // Tabla de pedidos archivados
    await db.execute('''
      CREATE TABLE archived_orders (
        id TEXT PRIMARY KEY,
        closingId TEXT NOT NULL,
        customerId TEXT NOT NULL,
        customerName TEXT NOT NULL,
        customerPhone TEXT,
        customerEmail TEXT,
        customerAddress TEXT,
        createdAt TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        deliveryTime TEXT,
        FOREIGN KEY (closingId) REFERENCES cash_closings (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE archived_order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        archivedOrderId TEXT NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        productPrice REAL NOT NULL,
        productEmoji TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        discount REAL,
        FOREIGN KEY (archivedOrderId) REFERENCES archived_orders (id)
      )
    ''');
  }

  // ==================== PRODUCTOS ====================
  Future<void> insertProduct(Product product) async {
    final db = await database;
    await db.insert(
      'products',
      product.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final result = await db.query('products');
    return result.map((json) => Product.fromJson(json)).toList();
  }

  Future<void> updateProduct(Product product) async {
    final db = await database;
    await db.update(
      'products',
      product.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    final db = await database;
    await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== CLIENTES ====================
  Future<void> insertCustomer(Customer customer) async {
    final db = await database;
    await db.insert(
      'customers',
      customer.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Customer>> getAllCustomers() async {
    final db = await database;
    final result = await db.query('customers');
    return result.map((json) => Customer.fromJson(json)).toList();
  }

  // ==================== PEDIDOS ====================
  Future<void> insertOrder(Order order) async {
    final db = await database;
    
    // Insertar el pedido
    await db.insert(
      'orders',
      {
        'id': order.id,
        'customerId': order.customer.id,
        'createdAt': order.createdAt.toIso8601String(),
        'status': order.status.name,
        'notes': order.notes,
        'deliveryTime': order.deliveryTime?.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Insertar los items del pedido
    for (var item in order.items) {
      await db.insert(
        'order_items',
        {
          'orderId': order.id,
          'productId': item.product.id,
          'quantity': item.quantity,
          'discount': item.discount,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<Order>> getAllOrders() async {
    final db = await database;
    
    // Obtener todos los pedidos
    final ordersData = await db.query('orders');
    List<Order> orders = [];

    for (var orderData in ordersData) {
      // Obtener el cliente del pedido
      final customerData = await db.query(
        'customers',
        where: 'id = ?',
        whereArgs: [orderData['customerId']],
      );
      
      if (customerData.isEmpty) continue;
      
      final customer = Customer.fromJson(customerData.first);

      // Obtener los items del pedido
      final itemsData = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [orderData['id']],
      );

      List<OrderItem> items = [];
      for (var itemData in itemsData) {
        final productData = await db.query(
          'products',
          where: 'id = ?',
          whereArgs: [itemData['productId']],
        );
        
        if (productData.isNotEmpty) {
          final product = Product.fromJson(productData.first);
          items.add(OrderItem(
            product: product,
            quantity: itemData['quantity'] as int,
            discount: itemData['discount'] as double?,
          ));
        }
      }

      orders.add(Order(
        id: orderData['id'] as String,
        customer: customer,
        items: items,
        createdAt: DateTime.parse(orderData['createdAt'] as String),
        status: OrderStatus.values.firstWhere((e) => e.name == orderData['status']),
        notes: orderData['notes'] as String?,
        deliveryTime: orderData['deliveryTime'] != null ? DateTime.parse(orderData['deliveryTime'] as String) : null,
      ));
    }

    return orders;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final db = await database;
    await db.update(
      'orders',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<void> updateOrder(Order order) async {
    final db = await database;
    
    // Actualizar la orden
    await db.update(
      'orders',
      {
        'customerId': order.customer.id,
        'status': order.status.name,
        'createdAt': order.createdAt.toIso8601String(),
        'notes': order.notes,
        'deliveryTime': order.deliveryTime?.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [order.id],
    );

    // Eliminar todos los items existentes del pedido
    await db.delete(
      'order_items',
      where: 'orderId = ?',
      whereArgs: [order.id],
    );

    // Insertar los nuevos items
    for (final item in order.items) {
      await db.insert('order_items', {
        'orderId': order.id,
        'productId': item.product.id,
        'quantity': item.quantity,
      });
    }
  }

  Future<void> deleteOrder(String id) async {
    final db = await database;
    
    // Eliminar items del pedido
    await db.delete(
      'order_items',
      where: 'orderId = ?',
      whereArgs: [id],
    );
    
    // Eliminar el pedido
    await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllOrders() async {
    final db = await database;
    await db.delete('order_items');
    await db.delete('orders');
  }

  // ==================== CAJA ====================
  Future<void> insertCashRegister(CashRegister register) async {
    final db = await database;
    await db.insert(
      'cash_registers',
      register.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<CashRegister?> getCurrentCashRegister() async {
    final db = await database;
    final result = await db.query(
      'cash_registers',
      where: 'isOpen = ?',
      whereArgs: [1],
      limit: 1,
    );
    
    if (result.isEmpty) return null;
    return CashRegister.fromJson(result.first);
  }

  Future<void> updateCashRegister(CashRegister register) async {
    final db = await database;
    await db.update(
      'cash_registers',
      register.toJson(),
      where: 'id = ?',
      whereArgs: [register.id],
    );
  }

  // ==================== CORTE DE CAJA ====================
  Future<void> insertCashClosing(CashClosing closing) async {
    final db = await database;
    await db.insert(
      'cash_closings',
      closing.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CashClosing>> getAllCashClosings() async {
    final db = await database;
    final result = await db.query(
      'cash_closings',
      orderBy: 'date DESC',
    );
    return result.map((json) => CashClosing.fromJson(json)).toList();
  }

  Future<List<CashClosing>> getCashClosingsByDateRange(DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.query(
      'cash_closings',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return result.map((json) => CashClosing.fromJson(json)).toList();
  }

  Future<void> deleteCashClosing(String closingId) async {
    final db = await database;
    
    // Eliminar items archivados de todos los pedidos asociados
    final archivedOrders = await db.query(
      'archived_orders',
      where: 'closingId = ?',
      whereArgs: [closingId],
    );
    
    for (var order in archivedOrders) {
      await db.delete(
        'archived_order_items',
        where: 'archivedOrderId = ?',
        whereArgs: [order['id']],
      );
    }
    
    // Eliminar pedidos archivados
    await db.delete(
      'archived_orders',
      where: 'closingId = ?',
      whereArgs: [closingId],
    );
    
    // Eliminar el corte de caja
    await db.delete(
      'cash_closings',
      where: 'id = ?',
      whereArgs: [closingId],
    );
  }

  // ==================== RESET DATABASE ====================
  Future<void> resetDatabase() async {
    final db = await database;
    
    // Eliminar todos los datos de todas las tablas
    await db.delete('archived_order_items');
    await db.delete('archived_orders');
    await db.delete('order_items');
    await db.delete('orders');
    await db.delete('customers');
    await db.delete('products');
    await db.delete('categories');
    await db.delete('cash_registers');
    await db.delete('cash_closings');
    
    print('🗑️ Base de datos limpiada completamente');
  }

  // ==================== CATEGORÍAS ====================
  Future<void> insertCategory(Category category) async {
    final db = await database;
    await db.insert(
      'categories',
      category.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final result = await db.query(
      'categories',
      orderBy: 'name ASC',
    );
    return result.map((json) => Category.fromJson(json)).toList();
  }

  Future<void> updateCategory(Category category) async {
    final db = await database;
    await db.update(
      'categories',
      category.toJson(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== PEDIDOS ARCHIVADOS ====================
  Future<void> archiveOrdersForClosing(String closingId, List<Order> orders) async {
    final db = await database;
    
    for (var order in orders) {
      // Archivar el pedido
      await db.insert(
        'archived_orders',
        {
          'id': order.id,
          'closingId': closingId,
          'customerId': order.customer.id,
          'customerName': order.customer.name,
          'customerPhone': order.customer.phone,
          'customerEmail': order.customer.email,
          'customerAddress': order.customer.address,
          'createdAt': order.createdAt.toIso8601String(),
          'status': order.status.name,
          'notes': order.notes,
          'deliveryTime': order.deliveryTime?.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Archivar los items del pedido
      for (var item in order.items) {
        await db.insert(
          'archived_order_items',
          {
            'archivedOrderId': order.id,
            'productId': item.product.id,
            'productName': item.product.name,
            'productPrice': item.product.price,
            'productEmoji': item.product.emoji,
            'quantity': item.quantity,
            'discount': item.discount,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
  }

  Future<List<Order>> getArchivedOrdersByClosingId(String closingId) async {
    final db = await database;
    
    final ordersData = await db.query(
      'archived_orders',
      where: 'closingId = ?',
      whereArgs: [closingId],
    );

    List<Order> orders = [];

    for (var orderData in ordersData) {
      // Crear el cliente desde los datos archivados
      final customer = Customer(
        id: orderData['customerId'] as String,
        name: orderData['customerName'] as String,
        phone: orderData['customerPhone'] as String?,
        email: orderData['customerEmail'] as String?,
        address: orderData['customerAddress'] as String?,
      );

      // Obtener los items archivados
      final itemsData = await db.query(
        'archived_order_items',
        where: 'archivedOrderId = ?',
        whereArgs: [orderData['id']],
      );

      List<OrderItem> items = [];
      for (var itemData in itemsData) {
        final product = Product(
          id: itemData['productId'] as String,
          name: itemData['productName'] as String,
          price: (itemData['productPrice'] as num).toDouble(),
          emoji: itemData['productEmoji'] as String,
        );
        items.add(OrderItem(
          product: product,
          quantity: itemData['quantity'] as int,
          discount: itemData['discount'] as double?,
        ));
      }

      orders.add(Order(
        id: orderData['id'] as String,
        customer: customer,
        items: items,
        createdAt: DateTime.parse(orderData['createdAt'] as String),
        status: OrderStatus.values.firstWhere((e) => e.name == orderData['status']),
        notes: orderData['notes'] as String?,
        deliveryTime: orderData['deliveryTime'] != null 
            ? DateTime.parse(orderData['deliveryTime'] as String) 
            : null,
      ));
    }

    return orders;
  }

  // ==================== USUARIOS ====================
  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<User?> getCurrentUser() async {
    final db = await database;
    final result = await db.query('users', limit: 1);
    if (result.isEmpty) return null;
    return User.fromJson(result.first);
  }

  Future<void> clearUsers() async {
    final db = await database;
    await db.delete('users');
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}

