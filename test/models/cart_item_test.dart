import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/models/movie.dart';

void main() {
  test('lineTotal multiplies the ticket price by the quantity', () {
    final CartItem item = CartItem(movie: interstellar, quantity: 3);
    expect(item.lineTotal, closeTo(38.97, 0.001));
  });

  test('lineTotal is zero when the quantity is zero', () {
    final CartItem item = CartItem(movie: shutterIsland, quantity: 0);
    expect(item.lineTotal, 0.0);
  });
}
