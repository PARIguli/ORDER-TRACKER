# Order Tracker

A cross-platform Flutter application for ecommerce sellers to manage and track customer orders from a single place. The project is designed for sellers who receive orders through WhatsApp and need a simple way to organize order information and status updates.

## Features

- Track ecommerce orders and their current status
- Store order data locally with SQLite
- Support for date and number formatting through `intl`
- Cross-platform Flutter project structure for Android, iOS, Linux, macOS, Web, and Windows
- Material Design interface with a custom application icon

## Tech stack

- **Flutter / Dart**
- **SQLite** via [`sqflite`](https://pub.dev/packages/sqflite)
- **Path** for platform-safe database paths
- **Intl** for formatting
- **Material Design** for the user interface

## Requirements

- Flutter SDK with Dart 3.0 or later
- A configured platform target such as Android Studio, Xcode, or a desktop toolchain

## Getting started

1. Clone the repository:

   ```bash
   git clone https://github.com/PARIguli/ORDER-TRACKER.git
   cd ORDER-TRACKER
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the application on an available device or emulator:

   ```bash
   flutter run
   ```

## Development commands

Run the test suite:

```bash
flutter test
```

Check the project for static analysis issues:

```bash
flutter analyze
```

Build a release artifact for a supported platform:

```bash
flutter build <platform>
```

Replace `<platform>` with a target such as `apk`, `ios`, `web`, `windows`, `macos`, or `linux`.

## Project structure

- `lib/` — application source code
- `assets/` — application assets and icons
- `test/` — Flutter tests
- `android/` — Android platform integration
- `ios/` — iOS platform integration
- `web/` — Web platform integration
- `linux/`, `macos/`, `windows/` — desktop platform integrations

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
