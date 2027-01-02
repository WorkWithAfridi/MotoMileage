# Moto Mileage

<div align="center">
  <img src="assets/readme/motomileage-cover.png" alt="Moto Mileage cover: the dotted speedometer app icon, the line &quot;Every ride, on the record.&quot;, the Today screen in the light theme and Insights in the dark theme" width="100%" />

  <p><strong>A private, offline-first logbook for motorcycle fuel, mileage, costs, and maintenance.</strong></p>
</div>

Moto Mileage helps riders keep a clear record of each bike’s running costs and service history. Add a bike, log refills and odometer readings, and use the automatically calculated mileage and expense summaries to understand how it is performing. All records stay on the device; the app does not require an account or cloud service.

## What's new in 3.3.0

- A new look in paper, ink and orange, with a new app icon and four tabs: Today, Log, Service and Insights.
- Service schedules by distance or time, costs, notes, papers with expiry dates, and optional reminders.
- Two Android home screen widgets, a shareable month in review and a service record PDF.
- Full backup and restore, and an introduction that explains the thinking behind the app.

## App screenshots

Rendered from the app’s own widgets in a Flutter test, using the local demo data. The widgets are captured on Android.

<table>
  <tr>
    <th>Today</th>
    <th>Log</th>
    <th>Service</th>
  </tr>
  <tr>
    <td align="center"><img src="assets/readme/screenshots/today.png" width="224" height="448" alt="Today: odometer, range and what needs attention" /></td>
    <td align="center"><img src="assets/readme/screenshots/log.png" width="224" height="448" alt="Log of refuels, services, costs and notes by month" /></td>
    <td align="center"><img src="assets/readme/screenshots/service.png" width="224" height="448" alt="Service jobs with dots showing how much of each interval is used" /></td>
  </tr>
  <tr>
    <th>Insights</th>
    <th>Your bike</th>
    <th>Month in review</th>
  </tr>
  <tr>
    <td align="center"><img src="assets/readme/screenshots/insights.png" width="224" height="448" alt="Insights with mileage, fuel cost and spending by month" /></td>
    <td align="center"><img src="assets/readme/screenshots/bike.png" width="224" height="448" alt="Bike page with totals and a calendar of logged days" /></td>
    <td align="center"><img src="assets/readme/screenshots/month-review.png" width="224" height="448" alt="Month in review picture ready to share" /></td>
  </tr>
  <tr>
    <th>Log fuel</th>
    <th>Introduction</th>
    <th>Papers</th>
  </tr>
  <tr>
    <td align="center"><img src="assets/readme/screenshots/log-fuel.png" width="224" height="448" alt="Log fuel form showing the mileage of the new tank" /></td>
    <td align="center"><img src="assets/readme/screenshots/introduction.png" width="224" height="448" alt="Introduction page with a slider that shows how mileage is measured" /></td>
    <td align="center"><img src="assets/readme/screenshots/papers.png" width="224" height="448" alt="Papers with expiry dates, milestones and the service record button" /></td>
  </tr>
</table>

<div align="center">
  <img src="assets/readme/screenshots/widgets.png" width="640" alt="Android home screen widgets: next services with a fuel button, and average mileage with range" />
</div>

## Features

- **Today:** the odometer, how far the tank should still go, and what needs attention. Log a due job in one tap, with undo.
- **Fuel log:** enter the odometer and two of quantity, price and total; the third is worked out. Mark partial tanks and missed refuels, and get a warning when a reading looks wrong.
- **Service schedules:** repeat any job by distance, by months, or whichever comes first. Keep cost, workshop, parts and notes for each service.
- **One timeline:** refuels, services, other costs and notes together, with search and filters.
- **Insights:** average mileage, monthly fuel cost, where the money went, the true cost per distance, best tank, price trend and a fuel station comparison.
- **Papers:** keep the expiry dates of insurance, registration and other documents. Only dates are stored, no numbers or scans.
- **Reminders:** optional notifications for services, papers and an odometer check-in, made on the phone.
- **Home screen widgets (Android):** the next services with a fuel button, and mileage with range. Long-press the app icon to log fuel.
- **Sharing:** a month in review as an image, and a bike's service record as a PDF.
- **Milestones:** distance, refuels and years of records, with no streaks to keep.
- **Your data:** CSV export, JSON backup, and restore from a file with a preview before anything changes.
- **Multiple bikes, nine languages:** units per bike; light and dark themes; English, Simplified Chinese, Hindi, Spanish, French, Bengali, Portuguese, Russian and Indonesian.

## First launch

A five-page introduction explains the thinking behind the app: why small numbers matter, why mileage is measured from full tank to full tank, how the service dots work, what was left out on purpose, and what to expect from the first refuels. Two pages can be tried by hand. Riders can skip the tour, add their first bike directly, or explore the empty garage first. Completion is saved locally. **How this app thinks** in Settings replays it, then returns to Settings and keeps existing records.

## Calculation behavior

Mileage is measured between full tanks. Partial refuels in between add their fuel to the next full tank, and a refuel marked as missed skips that one stretch. The average is total distance divided by total fuel. The first full tank only sets the starting point.

The odometer is the highest reading in any fuel, service or note record. The range estimate appears once a bike has a tank size and three full tanks; it counts down from the last full tank at the usual daily distance. True cost per distance adds services and other costs, spread over the tracked distance.

A scheduled service counts from the last time that job was logged. It shows as soon from 90% of its interval and as overdue once either limit is reached. Records from older versions keep the intervals they were saved with.

## Privacy and storage

The app is designed to work offline. SQLite stores values in a local key-value table, with most domain records serialized as JSON. There is no sign-in, backend, or cloud synchronization. Reminders are scheduled by the phone itself, and notification permission is asked for only when you turn one on. CSV export and JSON backup use the device’s file and sharing flows and are initiated by the user.

## Tech stack

- Flutter with Dart SDK `^3.10.7` and Material 3
- GetX for state management, navigation, and dependency injection
- `sqflite` for local persistence, with `path` and `path_provider` for file paths
- `fl_chart` for trend charts
- `flutter_local_notifications` and `timezone` for reminders; Kotlin for the Android widgets
- `file_selector` to open a backup
- `intl` for date formatting, `uuid` for record IDs, and `share_plus` for exports

## Design

Warm paper, ink and heavy Inter numerals, with one orange reserved for today, anything overdue or expiring, and the live bike. See the [design system](docs/design/DESIGN_SYSTEM.md) and [typography](docs/typography.md).

## Project structure

```text
lib/
  main.dart                 App entry point and startup initialization
  app/
    bindings/               Dependency registration
    calculations/           Mileage, range, service, reminder and milestone rules
    design_system/          Tokens, palette and shared components
    constants.dart          Storage keys and domain enums
    controllers/            Reactive state and business rules
    data/                   Built-in motorcycle care tips
    localization/           Supported locales and translations
    models/                 Serializable bike, fuel, and maintenance data
    repositories/           Persistence access for domain records
    services/               Storage, backup, export, and demo data
    theme/                  Light/dark Material theme wiring
    views/                  Screens, sheets, and reusable widgets
    utils/                  Formatting and asset helpers
assets/
  readme/                   README cover and app screenshots
  MotoMileage - Promotional Images/  Older store and product screenshots
test/                       Flutter tests and screenshot renderers
tool/                       Icon, translation and store picture builders
docs/                       Design system, decisions and project status
```

Views call controllers, controllers coordinate workflows and calculations, repositories read and write records through `LocalStorageService`, and models remain serializable. Register new services, repositories, and controllers in `InitialBinding`. When adding persistent user data, update backup and restore behavior as well as the related model and repository.

## Getting started

### Requirements

- Flutter stable with Dart SDK `^3.10.7`
- Xcode and an iOS Simulator for iOS development
- Android Studio or an Android SDK for Android development

### Run locally

```sh
git clone https://github.com/WorkWithAfridi/MotoMileage.git
cd MotoMileage
flutter pub get
flutter run
```

To select a simulator or device explicitly:

```sh
flutter devices
flutter run -d <device-id>
```

### Build

```sh
flutter build apk
flutter build appbundle
flutter build ios
```

Android release builds are signed with the key described in `android/key.properties`, which is not in the repository. Without that file they fall back to the debug key, which is fine for trying the app but is not accepted by Google Play.

Every push to `master` also builds an APK on GitHub and publishes it under [Releases](https://github.com/WorkWithAfridi/MotoMileage/releases). Those APKs use the debug key, so they cannot update a copy installed from Google Play.

### Pictures

```sh
# README screens, into build/screens/
flutter test test/readme_screenshots_test.dart --dart-define=CAPTURE=true

# Google Play icon, feature graphic and phone screenshots, into build/store/ (needs Python and Pillow)
flutter test test/store_screenshots_test.dart --dart-define=CAPTURE=true
python tool/build_store_images.py
```

## Development checks

```sh
dart format lib test
flutter analyze
flutter test
```

Android removes resources that only Dart refers to from release builds. List them in `android/app/src/main/res/raw/keep.xml`, and try notifications in a release build, because debug builds do not show the problem.

When changing fuel calculations, persistence, backup and restore, or bike deletion behavior, update targeted tests. For interface changes, review the affected flow on a simulator or device.

## License

Moto Mileage is licensed under the [MIT License](LICENSE).
