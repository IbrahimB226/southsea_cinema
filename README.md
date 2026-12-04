# Southsea Cinema

A Flutter app for browsing films, booking tickets and keeping a history of past bookings. The app is set up for Android only.

## Features

- Browse the films currently showing, loaded from a bundled JSON catalogue.
- Open a film to see its poster, age rating, screening time and synopsis, then choose how many tickets to book (up to five).
- Review the basket, including a £4.00 service charge, remove items and check out.
- Checkout saves a numbered booking in a local SQLite database. The confirmation shows the booking number.
- See past bookings below the basket, newest first. Three sample bookings are added the first time the app runs.
- Save profile details (address, email address and patron number) and a news preference on the device.
- Switch between light and dark mode in Settings. The choice is remembered after the app is closed.
- Move between pages with the navigation drawer.

## Platform

The app runs on Android only, because it saves bookings in a SQLite database file on the device. Use an Android emulator or a physical Android device. Running it in a browser or on a desktop shows a message explaining that the platform is not supported.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) with the Android toolchain set up.
- An Android emulator or device.
- Git.

### Clone

```bash
git clone <https://github.com/IbrahimB226/southsea_cinema>
cd southsea_cinema
```

### Install dependencies

```bash
flutter pub get
```

### Run

Start an Android emulator or connect a device, check that Flutter can see it, then run the app on it:

```bash
flutter devices
flutter run -d <emulator-5554>
```

Fully stop and restart the app (not a hot reload) after adding packages or changing the database.

## Tests

Run the automated unit and widget tests with:

```bash
flutter test
```

These tests use in-memory SQLite databases and in-memory preferences, so they do not need an Android emulator. Running the app itself does need an emulator or device.

To check formatting and static analysis, run:

```bash
dart format lib test
dart analyze
```

To measure test coverage, run `flutter test --coverage`. The report is written to `coverage/lcov.info`.

## Project structure

- `lib/models/` holds the data classes: `Movie`, `CartItem` and `Booking`.
- `lib/repository/` holds the film catalogue loader and the in-memory basket.
- `lib/database/` holds the SQLite database for saved bookings.
- `lib/views/` holds the home, film listing, basket and settings pages.
- `lib/widgets/` holds the navigation drawer, film card and primary button.
- `lib/theme.dart` holds the light and dark themes and the saved theme choice.
- `lib/constants.dart` holds the shared colours and text styles.
- `assets/data/movies.json` holds the film catalogue.
- `test/` mirrors the folders in `lib/`.

## Screenshots

### Home

The home page lists the films that are showing.

![A screenshot of the home page listing the films](images/home_screenshot.png)

### Basket and bookings

The basket shows the tickets, the service charge and the total due. Past bookings are listed below it.

![A screenshot of the basket with past bookings](images/basket_screenshot.png)

### Settings in light mode

Settings holds the profile details and the light mode switch.

![A screenshot of the settings page in light mode](images/settings_light_screenshot.png)