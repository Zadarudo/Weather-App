import 'dart:convert';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class WeatherService {
  static const BASE_URL = 'https://api.openweathermap.org/data/2.5/weather';
  static const FORECAST_URL = 'https://api.openweathermap.org/data/2.5/forecast';
  final String apiKey;

  WeatherService(this.apiKey);

  Future<Weather> getWeather(String cityName) async {
    final response = await http.get(
      Uri.parse('$BASE_URL?q=$cityName&appid=$apiKey&units=metric'),
    );

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<WeatherDetails> getWeatherDetails(String cityName) async {
    final response = await http.get(
      Uri.parse('$BASE_URL?q=$cityName&appid=$apiKey&units=metric'),
    );

    if (response.statusCode == 200) {
      return WeatherDetails.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load weather details');
    }
  }

  Future<List<ForecastDay>> getForecast(String cityName) async {
    final response = await http.get(
      Uri.parse('$FORECAST_URL?q=$cityName&appid=$apiKey&units=metric'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return _processForecastData(data);
    } else {
      throw Exception('Failed to load forecast data');
    }
  }

  List<ForecastDay> _processForecastData(Map<String, dynamic> data) {
    Map<String, ForecastDay> dailyForecasts = {};
    
    for (var item in data['list']) {
      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
      String dateKey = DateFormat('yyyy-MM-dd').format(dateTime);
      String displayDate = DateFormat('EEEE, MMM d').format(dateTime);
      
      double temp = item['main']['temp'].toDouble();
      String condition = item['weather'][0]['main'];
      
      if (dailyForecasts.containsKey(dateKey)) {
        // Update min/max temps
        if (temp > dailyForecasts[dateKey]!.maxTemp) {
          dailyForecasts[dateKey] = ForecastDay(
            date: dailyForecasts[dateKey]!.date,
            maxTemp: temp.round(),
            minTemp: dailyForecasts[dateKey]!.minTemp,
            condition: dailyForecasts[dateKey]!.condition,
          );
        }
        if (temp < dailyForecasts[dateKey]!.minTemp) {
          dailyForecasts[dateKey] = ForecastDay(
            date: dailyForecasts[dateKey]!.date,
            maxTemp: dailyForecasts[dateKey]!.maxTemp,
            minTemp: temp.round(),
            condition: dailyForecasts[dateKey]!.condition,
          );
        }
      } else {
        dailyForecasts[dateKey] = ForecastDay(
          date: displayDate,
          maxTemp: temp.round(),
          minTemp: temp.round(),
          condition: condition,
        );
      }
    }
    
    // Return only next 5 days
    return dailyForecasts.values.take(5).toList();
  }

  Future<String> getCurrentCity() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    String? city = placemarks[0].locality;
    return city ?? "";
  }
}