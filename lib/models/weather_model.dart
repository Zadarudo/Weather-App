class Weather {
  final String cityName;
  final double temperature;
  final String mainCondition;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.mainCondition,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      temperature: json['main']['temp'].toDouble(),
      mainCondition: json['weather'][0]['main'],
    );
  }
}

class WeatherDetails {
  final int humidity;
  final double windSpeed;
  final int pressure;
  final int feelsLike;
  final int visibility;
  final String description;

  WeatherDetails({
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.feelsLike,
    required this.visibility,
    required this.description,
  });

  factory WeatherDetails.fromJson(Map<String, dynamic> json) {
    return WeatherDetails(
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      pressure: json['main']['pressure'],
      feelsLike: json['main']['feels_like'].round(),
      visibility: json['visibility'] ?? 0,
      description: json['weather'][0]['description'],
    );
  }
}

class ForecastDay {
  final String date;
  final int maxTemp;
  final int minTemp;
  final String condition;

  ForecastDay({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
  });
}