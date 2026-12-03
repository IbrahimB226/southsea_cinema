import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repository/basket_repository.dart';
import 'package:southsea_cinema/views/movie_listing.dart';

void main() {
  setUp(() {
    BasketRepository.instance.clear();
  });

  tearDown(() {
    BasketRepository.instance.clear();
  });

  testWidgets('MovieListing shows the film details', (
    WidgetTester tester,
  ) async {
    await tester
        .pumpWidget(MaterialApp(home: MovieListing(movie: interstellar)));

    expect(find.text('Interstellar (12A)'), findsOneWidget);
    expect(find.text('19:30'), findsOneWidget);
    expect(find.text('Tickets (£12.99 each)'), findsOneWidget);
  });

  testWidgets('Adding tickets puts the film in the basket', (
    WidgetTester tester,
  ) async {
    await tester
        .pumpWidget(MaterialApp(home: MovieListing(movie: interstellar)));

    await tester.ensureVisible(find.byType(DropdownMenu<int>));
    await tester.tap(find.byType(DropdownMenu<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add to order'));
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    final List<CartItem> items = BasketRepository.instance.getItems();
    expect(items.length, 1);
    expect(items[0].movie.title, 'Interstellar');
    expect(items[0].quantity, 2);
    expect(find.text('2 ticket(s) added to your order'), findsOneWidget);
  });

  testWidgets('Adding zero tickets leaves the basket empty', (
    WidgetTester tester,
  ) async {
    await tester
        .pumpWidget(MaterialApp(home: MovieListing(movie: interstellar)));

    await tester.ensureVisible(find.text('Add to order'));
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    expect(BasketRepository.instance.getItems(), isEmpty);
  });
}
