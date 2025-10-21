import 'package:dio/dio.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather_models.dart';
import '../config/weather_config.dart';

class WeatherApiService {
  static const String _baseUrl = WeatherConfig.baseUrl;
  static const String _apiKey = WeatherConfig.apiKey;
  
  final Dio _dio = Dio();

  WeatherApiService() {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  Future<WeatherData> getCurrentWeatherByCity(String cityName) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'q': cityName,
          'appid': _apiKey,
          'units': WeatherConfig.units,
        },
      );

      if (response.statusCode == 200) {
        final weatherData = WeatherData.fromJson(response.data);
        
        // Get hourly and daily forecasts
        final forecasts = await getForecastByCity(cityName);
        weatherData.hourlyForecast.addAll(forecasts.hourlyForecast);
        weatherData.dailyForecast.addAll(forecasts.dailyForecast);
        
        return weatherData;
      } else {
        throw Exception('Failed to load weather data');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<WeatherData> getCurrentWeatherByLocation(double lat, double lon) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': WeatherConfig.units,
        },
      );

      if (response.statusCode == 200) {
        final weatherData = WeatherData.fromJson(response.data);
        
        // Get hourly and daily forecasts
        final forecasts = await getForecastByLocation(lat, lon);
        weatherData.hourlyForecast.addAll(forecasts.hourlyForecast);
        weatherData.dailyForecast.addAll(forecasts.dailyForecast);
        
        return weatherData;
      } else {
        throw Exception('Failed to load weather data');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<WeatherData> getForecastByCity(String cityName) async {
    try {
      final response = await _dio.get(
        '/forecast',
        queryParameters: {
          'q': cityName,
          'appid': _apiKey,
          'units': WeatherConfig.units,
        },
      );

      if (response.statusCode == 200) {
        return _parseForecastResponse(response.data);
      } else {
        throw Exception('Failed to load forecast data');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<WeatherData> getForecastByLocation(double lat, double lon) async {
    try {
      final response = await _dio.get(
        '/forecast',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': WeatherConfig.units,
        },
      );

      if (response.statusCode == 200) {
        return _parseForecastResponse(response.data);
      } else {
        throw Exception('Failed to load forecast data');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<LocationData>> searchCities(String query) async {
    try {
      final response = await _dio.get(
        '/find',
        queryParameters: {
          'q': query,
          'appid': _apiKey,
          'type': 'like',
          'sort': 'population',
          'cnt': 10,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> cities = response.data['list'];
        return cities.map((city) => LocationData.fromJson(city)).toList();
      } else {
        throw Exception('Failed to search cities');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  WeatherData _parseForecastResponse(Map<String, dynamic> data) {
    final List<dynamic> hourlyList = data['list'];
    final hourlyForecast = hourlyList
        .map((item) => HourlyForecast.fromJson(item))
        .toList();

    // Group hourly forecasts by day for daily forecast
    final Map<String, List<HourlyForecast>> dailyGroups = {};
    for (final forecast in hourlyForecast) {
      final dayKey = '${forecast.dateTime.year}-${forecast.dateTime.month}-${forecast.dateTime.day}';
      dailyGroups.putIfAbsent(dayKey, () => []).add(forecast);
    }

    final dailyForecast = dailyGroups.entries.map((entry) {
      final forecasts = entry.value;
      final maxTemp = forecasts.map((f) => f.temperature).reduce((a, b) => a > b ? a : b);
      final minTemp = forecasts.map((f) => f.temperature).reduce((a, b) => a < b ? a : b);
      final mainForecast = forecasts.first;

      return DailyForecast(
        date: mainForecast.dateTime,
        maxTemp: maxTemp,
        minTemp: minTemp,
        description: mainForecast.description,
        icon: mainForecast.icon,
        humidity: mainForecast.humidity,
        windSpeed: mainForecast.windSpeed,
        precipitation: mainForecast.precipitation,
      );
    }).toList();

    return WeatherData(
      cityName: data['city']['name'] ?? '',
      country: data['city']['country'] ?? '',
      temperature: 0,
      feelsLike: 0,
      description: '',
      icon: '',
      humidity: 0,
      windSpeed: 0,
      pressure: 0,
      visibility: 0,
      uvIndex: 0,
      dateTime: DateTime.now(),
      hourlyForecast: hourlyForecast,
      dailyForecast: dailyForecast,
    );
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timeout. Please check your internet connection.');
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 401) {
          return Exception('Invalid API key. Please check your OpenWeatherMap API key.');
        } else if (e.response?.statusCode == 404) {
          return Exception('City not found. Please try a different city name.');
        } else {
          return Exception('Server error: ${e.response?.statusCode}');
        }
      case DioExceptionType.cancel:
        return Exception('Request was cancelled');
      case DioExceptionType.connectionError:
        return Exception('No internet connection. Please check your network.');
      default:
        return Exception('An unexpected error occurred: ${e.message}');
    }
  }
}

class LocationService {
  static Future<Position?> getCurrentPosition() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requestPermission = await Geolocator.requestPermission();
        if (requestPermission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  static Future<String?> getCityNameFromCoordinates(double lat, double lon) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        return '${placemark.locality}, ${placemark.country}';
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
