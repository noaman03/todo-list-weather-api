import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/weather_model.dart';

class WeatherService {
  final String apiKey = "e8ee08a54821f4bdfdc16be7d24cef82";
  final String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<WeatherModel> getWeather() async {
    try {
      // Get current location
      final position = await _getCurrentLocation();

      // Make API request
      final response = await http.get(
        Uri.parse(
          '$baseUrl?lat=${position.latitude}&lon=${position.longitude}&units=metric&appid=$apiKey',
        ),
      );

      if (response.statusCode != 200) {
        print('API Error: ${response.body}');
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }

      return WeatherModel.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Error getting weather: $e');
    }
  }

  String getWeatherIconUrl(String icon) {
    return 'https://openweathermap.org/img/wn/$icon@2x.png';
  }
}
