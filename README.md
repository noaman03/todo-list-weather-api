# Todo List and Weather

An offline-first Flutter task manager with SQLite persistence, scheduled local reminders, calendar views, and a GPS-based OpenWeatherMap panel.

[![Download Android demo APK](https://img.shields.io/badge/download-Android%20demo%20APK-2ea44f?logo=android&logoColor=white)](https://github.com/noaman03/todo-list-and-weather/releases/download/v1.0.0-demo.1/Todo-Weather-v1.0.0-demo.1.apk)
[![Watch demo video](https://img.shields.io/badge/watch-demo%20video-e63946?logo=youtube&logoColor=white)](https://github.com/noaman03/todo-list-and-weather/releases/download/v1.0.0-demo.1/Todo-Weather-Demo.webm)

The APK is a debug-signed portfolio prerelease for side-loading and evaluation, not a production or Play Store build. The public build contains no OpenWeather API key, so weather remains disabled until configured.

## Project Status

Task storage and task-management interfaces are implemented locally. Weather integration is present in code but is not ready to run from a fresh clone because the OpenWeatherMap API key is an empty source-code value and no runtime configuration mechanism is implemented.

## Screenshots

<p align="center">
  <img width="180" alt="Todo application task list and weather summary" src="docs/screenshots/todo-home.webp">
  <img width="180" alt="Todo application due-date selector" src="docs/screenshots/todo-due-date.webp">
  <img width="180" alt="Todo application reminder-time selector" src="docs/screenshots/todo-time.webp">
  <img width="180" alt="Todo application calendar view" src="docs/screenshots/todo-calendar.webp">
  <img width="180" alt="Todo application add-task form with due date and reminder time" src="docs/screenshots/todo-add-task.jpg">
  <img width="180" alt="Todo application dark theme task list and weather summary" src="docs/screenshots/todo-home-dark.jpg">
</p>

## Features

- Create, edit, complete, search, filter, and delete tasks
- Store tasks and categories in the local `todo_database.db` SQLite database
- Display pending and completed task states
- Select due dates and times
- Browse tasks by date with a calendar
- Schedule and cancel local task notifications
- Persist light and dark theme preferences
- Request device location and fetch metric weather data
- Display loading, error, and retry states for weather requests

## Technology Stack

- Flutter and Dart
- Provider and `ChangeNotifier` for state management
- `sqflite` for local SQLite persistence
- `flutter_local_notifications` and `timezone` for reminders
- `table_calendar` for date navigation
- `geolocator` for GPS coordinates
- OpenWeatherMap Current Weather API

## Architecture

```text
lib/
  database/       SQLite initialization and task/category CRUD
  models/         Task, category, and weather data models
  providers/      Task, weather, and theme ChangeNotifier state
  screens/        Task, calendar, weather, and settings interfaces
  services/       Weather HTTP requests and local notifications
  widgets/        Reusable presentation components
```

`TaskProvider` coordinates task persistence and reminders. `WeatherProvider` calls `WeatherService`, which requests the current GPS position and then sends an HTTP GET request to:

```text
https://api.openweathermap.org/data/2.5/weather
```

The request includes latitude, longitude, `units=metric`, and an API key.

## Prerequisites

- Flutter SDK compatible with `pubspec.yaml`
- Android Studio or another Flutter-capable IDE
- Android device or emulator
- Location and notification permissions
- An OpenWeatherMap API key for weather requests

Only the Android runner is committed, so other platform builds are not configured in this repository.

## Installation

```bash
git clone https://github.com/noaman03/todo-list-and-weather.git
cd todo-list-and-weather
flutter pub get
```

## API Configuration

`lib/services/weather_service.dart` currently declares an empty `apiKey` string. The project has no environment loader, command-line definition, or backend proxy for this value.

Do not commit a real API key. Before using the weather feature, refactor the app to load the key from an appropriate runtime configuration or a protected backend. That refactor is intentionally not included in this documentation-only update.

## Running

```bash
flutter run
```

Task CRUD works without a network connection. Weather requires an enabled location service, granted location permission, internet access, and a valid API configuration.

## Validation

```bash
flutter analyze
flutter test
```

The repository contains a widget test, but no automated SQLite, weather API, notification, or permission integration tests were found.

## Known Limitations

- Weather requests fail until API-key configuration is implemented.
- `weather_service.dart` imports `package:http/http.dart`, while `http` is not declared as a direct dependency in `pubspec.yaml`.
- Notification scheduling sets the local timezone to `America/New_York`, regardless of the device location.
- Past reminder times are shifted to one minute after the current time.
- Weather is network-dependent and has no cached forecast or offline fallback.
- Only Android project files are committed.

## Security

Do not place API keys in source control. Restrict any OpenWeatherMap key by usage and account controls where supported, and avoid logging private location data.

## License

No software license has been selected. The absence of a license means reuse rights have not been granted.

## Contact

[Ahmed Noaman](https://github.com/noaman03) | [LinkedIn](https://www.linkedin.com/in/ahmed-noaman-07ab162b4)
