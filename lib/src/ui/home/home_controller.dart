import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/weather_models.dart';
import '../../services/weather_api_service.dart';
import '../../config/weather_config.dart';

class HomeController extends GetxController {
  final WeatherApiService _weatherApiService = WeatherApiService();
  
  // Observable variables
  final Rx<WeatherData?> currentWeather = Rx<WeatherData?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxList<LocationData> searchResults = <LocationData>[].obs;
  final RxBool isSearching = false.obs;
  final RxBool isLocationEnabled = false.obs;
  
  // Private variables
  String _lastSearchedCity = '';
  SharedPreferences? _prefs;

  @override
  void onInit() {
    super.onInit();
    _initializePreferences();
    _loadLastSearchedCity();
  }

  Future<void> _initializePreferences() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> _loadLastSearchedCity() async {
    if (_prefs != null) {
      _lastSearchedCity = _prefs!.getString('last_searched_city') ?? WeatherConfig.defaultCity;
      await getWeatherByCity(_lastSearchedCity);
    }
  }

  Future<void> _saveLastSearchedCity(String city) async {
    if (_prefs != null) {
      await _prefs!.setString('last_searched_city', city);
    }
  }

  Future<void> getWeatherByCity(String cityName) async {
    if (cityName.isEmpty) return;
    
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final weather = await _weatherApiService.getCurrentWeatherByCity(cityName);
      currentWeather.value = weather;
      _lastSearchedCity = cityName;
      await _saveLastSearchedCity(cityName);
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getWeatherByLocation() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final position = await LocationService.getCurrentPosition();
      if (position != null) {
        final weather = await _weatherApiService.getCurrentWeatherByLocation(
          position.latitude,
          position.longitude,
        );
        currentWeather.value = weather;
        isLocationEnabled.value = true;
        
        // Save the city name for future reference
        final cityName = await LocationService.getCityNameFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (cityName != null) {
          _lastSearchedCity = cityName;
          await _saveLastSearchedCity(cityName);
        }
      } else {
        errorMessage.value = 'Location permission denied or unavailable';
        Get.snackbar(
          'Location Error',
          'Please enable location permissions to get weather for your current location.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchCities(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }
    
    isSearching.value = true;
    
    try {
      final results = await _weatherApiService.searchCities(query);
      searchResults.value = results;
    } catch (e) {
      searchResults.clear();
      Get.snackbar(
        'Search Error',
        'Failed to search cities: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSearching.value = false;
    }
  }

  void selectCity(LocationData city) {
    searchQuery.value = '${city.cityName}, ${city.country}';
    searchResults.clear();
    getWeatherByCity('${city.cityName}, ${city.country}');
  }

  void clearSearch() {
    searchQuery.value = '';
    searchResults.clear();
  }

  void refreshWeather() {
    if (_lastSearchedCity.isNotEmpty) {
      getWeatherByCity(_lastSearchedCity);
    }
  }

  String getLastSearchedCity() {
    return _lastSearchedCity;
  }

  bool get hasWeatherData => currentWeather.value != null;
  bool get hasError => errorMessage.value.isNotEmpty;
  bool get isSearchingCities => isSearching.value;
  bool get hasSearchResults => searchResults.isNotEmpty;
}