// Weather App Configuration
// 
// IMPORTANT: Replace 'YOUR_API_KEY_HERE' with your actual OpenWeatherMap API key
// 
// To get your API key:
// 1. Visit https://openweathermap.org/api
// 2. Sign up for a free account
// 3. Go to API keys section
// 4. Generate a new API key
// 5. Copy the key and replace 'YOUR_API_KEY_HERE' below

class WeatherConfig {
  // Replace this with your actual OpenWeatherMap API key
  static const String apiKey = '85644e45050b81681be74bf21f6b2eaa';
  
  // API base URL
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  
  // Default city if no location is available
  static const String defaultCity = 'London';
  
  // Units for temperature (metric, imperial, kelvin)
  static const String units = 'metric';
  
  // Language for weather descriptions
  static const String language = 'en';
  
  // Cache duration in minutes
  static const int cacheDurationMinutes = 10;
}
