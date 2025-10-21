# Weather App Flutter

A modern, beautiful weather application built with Flutter that provides current weather conditions, hourly forecasts, and 7-day weather predictions.

## Features

- 🌤️ **Current Weather**: Real-time weather conditions with detailed information
- 📍 **Location Services**: Get weather for your current location
- 🔍 **City Search**: Search and select any city worldwide
- ⏰ **Hourly Forecast**: 24-hour weather predictions
- 📅 **7-Day Forecast**: Weekly weather outlook
- 🎨 **Modern UI**: Beautiful gradient design with smooth animations
- 📱 **Responsive**: Works on all screen sizes
- 🔄 **Pull to Refresh**: Easy data refresh functionality

## Screenshots

The app features a beautiful gradient background with:
- Current temperature and weather conditions
- Weather details (humidity, wind speed, pressure, visibility)
- Hourly forecast cards
- 7-day forecast list
- Search functionality with city suggestions

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- OpenWeatherMap API key

### 2. Get OpenWeatherMap API Key

1. Visit [OpenWeatherMap](https://openweathermap.org/api)
2. Sign up for a free account
3. Generate an API key
4. Copy your API key

### 3. Configure API Key

1. Open `lib/src/services/weather_api_service.dart`
2. Replace `YOUR_API_KEY_HERE` with your actual API key:

```dart
static const String _apiKey = 'your_actual_api_key_here';
```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── src/
│   ├── models/
│   │   └── weather_models.dart        # Data models
│   ├── services/
│   │   └── weather_api_service.dart   # API service
│   └── ui/
│       ├── components/
│       │   └── weather_components.dart # Reusable UI components
│       └── home/
│           ├── home_binding.dart      # Dependency injection
│           ├── home_controller.dart   # Business logic
│           └── home_screen.dart       # Main UI screen
```

## Dependencies

- **get**: State management and dependency injection
- **dio**: HTTP client for API calls
- **intl**: Date and time formatting
- **geolocator**: Location services
- **geocoding**: Address geocoding
- **permission_handler**: Permission management
- **shared_preferences**: Local data storage

## API Endpoints Used

- **Current Weather**: `/weather`
- **5-Day Forecast**: `/forecast`
- **City Search**: `/find`

## Permissions

The app requires the following permissions:

### Android
- `INTERNET`: For API calls
- `ACCESS_FINE_LOCATION`: For precise location
- `ACCESS_COARSE_LOCATION`: For approximate location
- `ACCESS_NETWORK_STATE`: For network status

### iOS
- Location permissions are handled automatically by the system

## Customization

### Colors
The app uses a beautiful blue gradient theme. You can customize colors in `home_screen.dart`:

```dart
gradient: LinearGradient(
  colors: [
    Color(0xFF1E3C72),  // Dark blue
    Color(0xFF2A5298),  // Light blue
  ],
),
```

### Fonts
The app uses Poppins font family. You can change fonts in `pubspec.yaml` and `main.dart`.

### Weather Icons
Weather icons are loaded from OpenWeatherMap's icon service. You can customize the icon URL in `WeatherUtils.getWeatherIcon()`.

## Troubleshooting

### Common Issues

1. **API Key Error**: Make sure you've replaced the placeholder API key with your actual key
2. **Location Permission**: Ensure location permissions are granted
3. **Network Error**: Check your internet connection
4. **Build Errors**: Run `flutter clean` and `flutter pub get`

### Error Messages

- **"Invalid API key"**: Check your OpenWeatherMap API key
- **"City not found"**: Try a different city name or check spelling
- **"Location permission denied"**: Enable location permissions in device settings

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- [OpenWeatherMap](https://openweathermap.org/) for weather data API
- [Flutter](https://flutter.dev/) for the amazing framework
- [GetX](https://github.com/jonataslaw/getx) for state management

## Support

If you encounter any issues or have questions, please:
1. Check the troubleshooting section
2. Search existing issues
3. Create a new issue with detailed information

---

Made with ❤️ using Flutter