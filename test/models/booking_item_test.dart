import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking_item.dart';

void main() {
  const BookingItem item = BookingItem(
    movieId: '1',
    movieTitle: 'Interstellar',
    unitPrice: 12.99,
    quantity: 2,
  );

  test('New items omit database ids and convert to map', () {
    expect(item.id, isNull);
    expect(item.bookingId, isNull);
    expect(item.toMap(), <String, Object?>{
      'movie_id': '1',
      'movie_title': 'Interstellar',
      'unit_price': 12.99,
      'quantity': 2,
    });
  });

  test('Saved items include their ids in the map', () {
    const BookingItem saved = BookingItem(
      id: 5,
      bookingId: 9,
      movieId: '2',
      movieTitle: 'Shutter Island',
      unitPrice: 11.99,
      quantity: 1,
    );
    final Map<String, Object?> map = saved.toMap();
    expect(map['id'], 5);
    expect(map['booking_id'], 9);
  });

  test('A database map converts back into an item', () {
    final Map<String, Object?> row = <String, Object?>{
      'id': 4,
      'booking_id': 7,
      'movie_id': '2',
      'movie_title': 'Shutter Island',
      'unit_price': 11.99,
      'quantity': 3,
    };
    final BookingItem restored = BookingItem.fromMap(row);
    expect(restored.id, 4);
    expect(restored.bookingId, 7);
    expect(restored.movieId, '2');
    expect(restored.movieTitle, 'Shutter Island');
    expect(restored.unitPrice, 11.99);
    expect(restored.quantity, 3);
    expect(restored.toMap(), row);
  });

  test('Whole-number SQLite prices become doubles', () {
    final Map<String, Object?> row = item.toMap();
    row['unit_price'] = 6;
    final BookingItem restored = BookingItem.fromMap(row);
    expect(restored.unitPrice, 6.0);
    expect(restored.unitPrice, isA<double>());
  });

  test('lineTotal multiplies the unit price by the quantity', () {
    expect(item.lineTotal, closeTo(25.98, 0.001));
  });
}
