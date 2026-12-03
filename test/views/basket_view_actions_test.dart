import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repository/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    BasketRepository.instance.clear();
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
    BasketRepository.instance.clear();
    await CinemaDatabase.instance.close();
  });

  testWidgets('Deleting an item removes it from the basket', (
    WidgetTester tester,
  ) async {
    BasketRepository.instance.addItem(
      CartItem(movie: interstellar, quantity: 1),
    );
    BasketRepository.instance.addItem(
      CartItem(movie: shutterIsland, quantity: 1),
    );

    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: BasketView()));
      await tester.pumpAndSettle();
    });
    await tester.pump();

    expect(find.text('Interstellar'), findsOneWidget);
    expect(find.text('Shutter Island'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.delete).first);
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();

    expect(BasketRepository.instance.getItems().length, 1);
    expect(find.text('Interstellar'), findsNothing);
    expect(find.text('Shutter Island'), findsOneWidget);
  });

  testWidgets('Checking out an empty basket saves nothing', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: BasketView()));
      await tester.pumpAndSettle();
    });
    await tester.pump();

    await tester.ensureVisible(find.text('Checkout'));
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    expect(find.text('Your basket is empty'), findsNWidgets(2));
    final List<dynamic>? bookings = await tester.runAsync(() async {
      return await CinemaDatabase.instance.getAllBookings();
    });
    expect(bookings, isNotNull);
    if (bookings != null) {
      expect(bookings, isEmpty);
    }
  });

  testWidgets('A bookings load failure shows an error message', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      final Database database = await CinemaDatabase.instance.database;
      await database.execute('DROP TABLE bookings');
      await tester.pumpWidget(const MaterialApp(home: BasketView()));
      await tester.pumpAndSettle();
    });
    await tester.pump();

    expect(find.textContaining('Could not load bookings'), findsOneWidget);
  });
}
