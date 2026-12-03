import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 2,
        onConfigure: CinemaDatabase.instance.configureDatabase,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  Booking buildBooking(int bookingNumber, String summary, double total) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }

  BookingItem buildItem(String title, double price, int quantity) {
    return BookingItem(
      movieId: title,
      movieTitle: title,
      unitPrice: price,
      quantity: quantity,
    );
  }

  test('insertBooking stores a booking and returns its id', () async {
    final int id = await CinemaDatabase.instance.insertBooking(
      buildBooking(1001, '1 x Interstellar', 7.50),
    );
    expect(id, greaterThan(0));

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(bookings[0].summary, '1 x Interstellar');
    expect(bookings[0].total, 7.50);
  });

  test('getNextBookingNumber increments the current maximum', () async {
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 1001);

    await CinemaDatabase.instance.insertBooking(
      buildBooking(1005, 'Booking', 5.0),
    );
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 1006);
  });

  test('getAllBookings returns highest booking number first', () async {
    await CinemaDatabase.instance.insertBooking(
      buildBooking(1001, 'First', 5.0),
    );
    await CinemaDatabase.instance.insertBooking(
      buildBooking(1003, 'Third', 9.0),
    );
    await CinemaDatabase.instance.insertBooking(
      buildBooking(1002, 'Second', 7.0),
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings[0].bookingNumber, 1003);
    expect(bookings[1].bookingNumber, 1002);
    expect(bookings[2].bookingNumber, 1001);
  });

  test('A fresh table has no bookings', () async {
    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings, isEmpty);
  });

  test('insertBookingWithItems saves the booking and all its items', () async {
    final int bookingId = await CinemaDatabase.instance.insertBookingWithItems(
      buildBooking(1001, '2 x Interstellar, 1 x Shutter Island', 41.97),
      <BookingItem>[
        buildItem('Interstellar', 12.99, 2),
        buildItem('Shutter Island', 11.99, 1),
      ],
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings[0].id, bookingId);

    final Map<int, List<BookingItem>> grouped =
        await CinemaDatabase.instance.getItemsByBooking();
    final List<BookingItem>? items = grouped[bookingId];
    expect(items, isNotNull);
    if (items != null) {
      expect(items.length, 2);
      expect(items[0].movieTitle, 'Interstellar');
      expect(items[0].quantity, 2);
      expect(items[0].unitPrice, 12.99);
      expect(items[0].bookingId, bookingId);
      expect(items[1].movieTitle, 'Shutter Island');
    }
  });

  test('A failed item insert rolls back the whole booking', () async {
    await expectLater(
      CinemaDatabase.instance.insertBookingWithItems(
        buildBooking(1001, 'Half saved', 10.0),
        <BookingItem>[
          buildItem('Interstellar', 12.99, 2),
          buildItem('Shutter Island', 11.99, 0),
        ],
      ),
      throwsA(isA<DatabaseException>()),
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    final Map<int, List<BookingItem>> grouped =
        await CinemaDatabase.instance.getItemsByBooking();
    expect(bookings, isEmpty);
    expect(grouped, isEmpty);
  });

  test('Foreign keys stop an item pointing at a missing booking', () async {
    final Database db = await CinemaDatabase.instance.database;
    await expectLater(
      db.insert('booking_items', <String, Object?>{
        'booking_id': 999,
        'movie_id': '1',
        'movie_title': 'Interstellar',
        'unit_price': 12.99,
        'quantity': 1,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('Upgrading a version 1 database keeps existing bookings', () async {
    await CinemaDatabase.instance.close();
    final Directory tempDir = Directory.systemTemp.createTempSync('cinema_db_');
    final String filePath = join(tempDir.path, 'migration_test.db');

    try {
      final Database oldDatabase =
          await databaseFactoryFfiNoIsolate.openDatabase(
        filePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (Database db, int version) async {
            await db.execute('''
              CREATE TABLE bookings (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                booking_number INTEGER NOT NULL,
                summary TEXT NOT NULL,
                total REAL NOT NULL,
                date TEXT NOT NULL
              )
            ''');
            await db.insert('bookings', <String, Object?>{
              'booking_number': 1003,
              'summary': '2 x Interstellar',
              'total': 15.00,
              'date': '18/04/2026 12:45',
            });
          },
        ),
      );
      await oldDatabase.close();

      final Database upgraded = await databaseFactoryFfiNoIsolate.openDatabase(
        filePath,
        options: OpenDatabaseOptions(
          version: 2,
          onConfigure: CinemaDatabase.instance.configureDatabase,
          onCreate: CinemaDatabase.instance.createTables,
          onUpgrade: CinemaDatabase.instance.upgradeDatabase,
        ),
      );
      CinemaDatabase.instance.setDatabase(upgraded);

      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();
      expect(bookings.length, 1);
      expect(bookings[0].bookingNumber, 1003);
      expect(bookings[0].summary, '2 x Interstellar');
      expect(bookings[0].total, 15.00);

      expect(await CinemaDatabase.instance.getItemsByBooking(), isEmpty);

      final int newId = await CinemaDatabase.instance.insertBookingWithItems(
        buildBooking(1004, '1 x Interstellar', 16.99),
        <BookingItem>[buildItem('Interstellar', 12.99, 1)],
      );
      final Map<int, List<BookingItem>> grouped =
          await CinemaDatabase.instance.getItemsByBooking();
      expect(grouped[newId]?.length, 1);
    } finally {
      await CinemaDatabase.instance.close();
      tempDir.deleteSync(recursive: true);
    }
  });
}
