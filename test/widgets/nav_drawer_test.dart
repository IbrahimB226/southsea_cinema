import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

Widget buildApp() {
  return MaterialApp(
    home: const Scaffold(
      drawer: NavDrawer(),
      body: SizedBox(),
    ),
    routes: {
      '/basket': (BuildContext context) {
        return const Scaffold(body: Text('Basket page'));
      },
      '/settings': (BuildContext context) {
        return const Scaffold(body: Text('Settings page'));
      },
    },
  );
}

Future<void> openDrawer(WidgetTester tester) async {
  final ScaffoldState scaffold = tester.state<ScaffoldState>(
    find.byType(Scaffold),
  );
  scaffold.openDrawer();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('The drawer lists the app title and three pages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await openDrawer(tester);

    expect(find.text('Southsea Cinema'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Basket'), findsOneWidget);
    expect(find.text('My Settings'), findsOneWidget);
  });

  testWidgets('Tapping My Basket opens the basket route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await openDrawer(tester);

    await tester.tap(find.text('My Basket'));
    await tester.pumpAndSettle();

    expect(find.text('Basket page'), findsOneWidget);
  });

  testWidgets('Tapping My Settings opens the settings route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await openDrawer(tester);

    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings page'), findsOneWidget);
  });

  testWidgets('The close button closes the drawer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await openDrawer(tester);
    expect(find.text('My Basket'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('My Basket'), findsNothing);
  });

  testWidgets('A tile without a route just closes the drawer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          drawer: Drawer(child: DrawerTile(title: 'Plain tile')),
          body: SizedBox(),
        ),
      ),
    );
    await openDrawer(tester);
    expect(find.text('Plain tile'), findsOneWidget);

    await tester.tap(find.text('Plain tile'));
    await tester.pumpAndSettle();

    expect(find.text('Plain tile'), findsNothing);
  });
}
