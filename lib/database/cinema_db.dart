import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:sqflite/sqflite.dart';

class CinemaDatabase {
  CinemaDatabase._internal();

  static final CinemaDatabase instance = CinemaDatabase._internal();

  static const int databaseVersion = 2;

  static Database? _database;

  void setDatabase(Database? db) {
    _database = db;
  }

  Future<Database> get database async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      return cachedDatabase;
    }
    final Database db = await _initDB('cinema_data.db');
    _database = db;
    return db;
  }

  Future<Database> _initDB(String fileName) async {
    final String folder = await getDatabasesPath();
    final String filePath = join(folder, fileName);
    final Database db = await openDatabase(
      filePath,
      version: databaseVersion,
      onConfigure: configureDatabase,
      onCreate: _createDB,
      onUpgrade: upgradeDatabase,
    );
    return db;
  }

  Future<void> configureDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_number INTEGER NOT NULL,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
    await createItemsTable(db);
  }

  Future<void> createItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS booking_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_id INTEGER NOT NULL REFERENCES bookings(id),
        movie_id TEXT NOT NULL,
        movie_title TEXT NOT NULL,
        unit_price REAL NOT NULL CHECK (unit_price >= 0),
        quantity INTEGER NOT NULL CHECK (quantity > 0)
      )
    ''');
  }

  Future<void> upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await createItemsTable(db);
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await createTables(db, version);

    await db.insert('bookings', <String, Object?>{
      'booking_number': 1003,
      'summary': '2 x Interstellar',
      'total': 15.00,
      'date': '18/04/2026 12:45',
    });
    await db.insert('bookings', <String, Object?>{
      'booking_number': 1002,
      'summary': '1 x Shutter Island',
      'total': 7.50,
      'date': '02/03/2026 18:10',
    });
    await db.insert('bookings', <String, Object?>{
      'booking_number': 1001,
      'summary': '3 x Interstellar',
      'total': 22.50,
      'date': '11/01/2026 13:02',
    });
  }

  Future<int> insertBooking(Booking booking) async {
    final Database db = await database;
    final int id = await db.insert('bookings', booking.toMap());
    return id;
  }

  Future<int> insertBookingWithItems(
    Booking booking,
    List<BookingItem> items,
  ) async {
    final Database db = await database;
    final int bookingId = await db.transaction((Transaction txn) async {
      final int newId = await txn.insert('bookings', booking.toMap());
      for (final BookingItem item in items) {
        final Map<String, Object?> row = item.toMap();
        row['booking_id'] = newId;
        await txn.insert('booking_items', row);
      }
      return newId;
    });
    return bookingId;
  }

  Future<List<Booking>> getAllBookings() async {
    final Database db = await database;
    final List<Map<String, Object?>> records = await db.query(
      'bookings',
      orderBy: 'booking_number DESC',
    );

    final List<Booking> bookings = [];
    for (final Map<String, Object?> row in records) {
      bookings.add(Booking.fromMap(row));
    }
    return bookings;
  }

  Future<Map<int, List<BookingItem>>> getItemsByBooking() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'booking_items',
      orderBy: 'id ASC',
    );

    final Map<int, List<BookingItem>> grouped = {};
    for (final Map<String, Object?> row in rows) {
      final BookingItem item = BookingItem.fromMap(row);
      final int? bookingId = item.bookingId;
      if (bookingId == null) {
        continue;
      }
      final List<BookingItem>? existing = grouped[bookingId];
      if (existing == null) {
        grouped[bookingId] = [item];
      } else {
        existing.add(item);
      }
    }
    return grouped;
  }

  Future<int> getNextBookingNumber() async {
    final Database db = await database;
    final List<Map<String, Object?>> records = await db.rawQuery(
      'SELECT MAX(booking_number) as max_num FROM bookings',
    );

    if (records.isEmpty) {
      return 1001;
    }
    final Object? maxValue = records[0]['max_num'];
    if (maxValue == null) {
      return 1001;
    }

    final int currentMax = maxValue as int;
    return currentMax + 1;
  }

  Future<void> close() async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      await cachedDatabase.close();
      _database = null;
    }
  }
}
