class WeatherData {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final String description;
  final String icon;
  final double humidity;
  final double windSpeed;
  final double pressure;
  final double visibility;
  final double uvIndex;
  final DateTime dateTime;
  final List<HourlyForecast> hourlyForecast;
  final List<DailyForecast> dailyForecast;

  WeatherData({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.visibility,
    required this.uvIndex,
    required this.dateTime,
    required this.hourlyForecast,
    required this.dailyForecast,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      cityName: json['name'] ?? '',
      country: json['sys']['country'] ?? '',
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      feelsLike: (json['main']['feels_like'] ?? 0).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      humidity: (json['main']['humidity'] ?? 0).toDouble(),
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
      pressure: (json['main']['pressure'] ?? 0).toDouble(),
      visibility: (json['visibility'] ?? 0).toDouble() / 1000, // Convert to km
      uvIndex: 0, // Will be set separately
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] ?? 0) * 1000,
      ),
      hourlyForecast: [],
      dailyForecast: [],
    );
  }
}

class HourlyForecast {
  final DateTime dateTime;
  final double temperature;
  final String description;
  final String icon;
  final double humidity;
  final double windSpeed;
  final double precipitation;

  HourlyForecast({
    required this.dateTime,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.precipitation,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] ?? 0) * 1000,
      ),
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      humidity: (json['main']['humidity'] ?? 0).toDouble(),
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
      precipitation: (json['pop'] ?? 0).toDouble(),
    );
  }
}

class DailyForecast {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final String description;
  final String icon;
  final double humidity;
  final double windSpeed;
  final double precipitation;

  DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.precipitation,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      date: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] ?? 0) * 1000,
      ),
      maxTemp: (json['temp']['max'] ?? 0).toDouble(),
      minTemp: (json['temp']['min'] ?? 0).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      humidity: (json['humidity'] ?? 0).toDouble(),
      windSpeed: (json['wind_speed'] ?? 0).toDouble(),
      precipitation: (json['pop'] ?? 0).toDouble(),
    );
  }
}

class LocationData {
  final double latitude;
  final double longitude;
  final String cityName;
  final String country;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.country,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      latitude: (json['lat'] ?? 0).toDouble(),
      longitude: (json['lon'] ?? 0).toDouble(),
      cityName: json['name'] ?? '',
      country: json['country'] ?? '',
    );
  }
}

enum WeatherCondition {
  clear,
  clouds,
  rain,
  snow,
  thunderstorm,
  drizzle,
  mist,
  fog,
  haze,
  dust,
  sand,
  ash,
  squall,
  tornado,
}

class WeatherUtils {
  static WeatherCondition getWeatherCondition(String icon) {
    switch (icon.substring(0, 2)) {
      case '01':
        return WeatherCondition.clear;
      case '02':
      case '03':
      case '04':
        return WeatherCondition.clouds;
      case '09':
      case '10':
        return WeatherCondition.rain;
      case '11':
        return WeatherCondition.thunderstorm;
      case '13':
        return WeatherCondition.snow;
      case '50':
        return WeatherCondition.mist;
      default:
        return WeatherCondition.clear;
    }
  }

  static String getWeatherIcon(String icon) {
    return 'https://openweathermap.org/img/wn/$icon@2x.png';
  }

  static String formatTemperature(double temp) {
    return '${temp.round()}°';
  }

  static String formatWindSpeed(double speed) {
    return '${(speed * 3.6).round()} km/h';
  }

  static String formatPressure(double pressure) {
    return '${pressure.round()} hPa';
  }

  static String formatHumidity(double humidity) {
    return '${humidity.round()}%';
  }

  static String formatVisibility(double visibility) {
    return '${visibility.round()} km';
  }
}
