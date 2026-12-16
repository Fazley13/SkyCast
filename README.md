# SkyCast 🌤️

A Flutter-based weather forecast application that provides real-time weather information, hourly forecasts, and a 7-day weather outlook. SkyCast uses location services to retrieve weather information for the user's current location and supports searching for weather conditions in different cities.

## Features

- **Current Weather:** View current temperature and weather conditions.
- **GPS-Based Location:** Automatically fetch weather information based on your current location.
- **City Search:** Search for cities to check their weather conditions.
- **Hourly Forecast:** View upcoming hourly weather information.
- **7-Day Forecast:** Check weather predictions for the next seven days.
- **Weather Details:** View additional information, including:
  - Feels-like temperature
  - Humidity
  - Wind speed
  - UV index
  - Precipitation
- **Refresh Weather:** Manually refresh weather information.
- **Custom App Icon:** Includes a custom-designed launcher icon.

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Primary programming language |
| Material Design | Application UI components |
| Open-Meteo Weather API | Current weather and forecast data |
| Open-Meteo Geocoding API | City search and location coordinates |
| Geolocator | Device location and GPS services |
| HTTP | API requests and network communication |
| Intl | Date and time formatting |
| Flutter Launcher Icons | Custom Android launcher icon generation |

## APIs Used

SkyCast uses the free [Open-Meteo API](https://open-meteo.com/) for weather information.

- **Weather Forecast API:** `https://api.open-meteo.com/v1/forecast`
- **Geocoding API:** `https://geocoding-api.open-meteo.com/v1/search`

Weather information is retrieved using geographic coordinates, while the geocoding service converts searched city names into coordinates.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android device or emulator

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/YOUR_USERNAME/SkyCast.git
   ```

2. Navigate to the project directory:

   ```bash
   cd SkyCast
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```

## Build APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Permissions

SkyCast requires the following Android permissions:

- `INTERNET` — To retrieve weather data from Open-Meteo.
- `ACCESS_FINE_LOCATION` — To access precise device location.
- `ACCESS_COARSE_LOCATION` — To access approximate device location.

Location access is requested at runtime.

## Data Source & Attribution

Weather forecasts and geocoding information are provided by [Open-Meteo](https://open-meteo.com/).

Open-Meteo provides free weather API access for non-commercial use, subject to its applicable terms and attribution requirements.

## License

This project is developed for educational and portfolio purposes.

