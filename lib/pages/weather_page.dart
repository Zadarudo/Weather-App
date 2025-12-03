import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/weather_service.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _weatherService = WeatherService('db2f45b802c03918acc73774c89e62ff');
  Weather? _weather;
  List<ForecastDay>? _forecast;
  WeatherDetails? _details;

  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  _fetchWeather() async {
    String cityName = await _weatherService.getCurrentCity();

    try {
      final weather = await _weatherService.getWeather(cityName);
      final forecast = await _weatherService.getForecast(cityName);
      final details = await _weatherService.getWeatherDetails(cityName);

      setState(() {
        _weather = weather;
        _forecast = forecast;
        _details = details;
      });
    } catch (e) {
      print(e);
    }
  }

  String getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return 'assets/sunny.json';

    switch (mainCondition.toLowerCase()) {
      case 'clouds':
        return 'assets/cloudy.json';
      case 'rain':
        return 'assets/rain.json';
      case 'drizzle':
        return 'assets/rain.json';
      case 'thunderstorm':
        return 'assets/storm.json';
      case 'snow':
        return 'assets/snow.json';
      case 'mist':
      case 'smoke':
      case 'dust':
        return 'assets/mist.json';
      case 'haze':
      case 'fog':
        return 'assets/foggy.json';
      case 'clear':
        return 'assets/sunny.json';
      default:
        return 'assets/sunny.json';
    }
  }

  String getWeatherEmoji(String? mainCondition) {
    if (mainCondition == null) return '☀️';

    switch (mainCondition.toLowerCase()) {
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'drizzle':
        return '🌦️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'fog':
        return '🌫️';
      case 'clear':
        return '☀️';
      default:
        return '☀️';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [_buildMainWeatherPage(), _buildDetailedWeatherPage()],
          ),
          // Page indicators
          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPageIndicator(0),
                  SizedBox(height: 8),
                  _buildPageIndicator(1),
                ],
              ),
            ),
          ),
          // Scroll hint on first page
          if (_currentPage == 0)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Swipe up for details',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    SizedBox(height: 8),
                    Icon(
                      Icons.keyboard_arrow_up,
                      color: Colors.white70,
                      size: 32,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(int index) {
    return Container(
      width: 8,
      height: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? Colors.white : Colors.white38,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildMainWeatherPage() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _getGradientColors(),
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Icon(Icons.location_on, color: Colors.white70, size: 20),
                  SizedBox(height: 8),
                  Text(
                    _weather?.cityName ?? "Loading...",
                    style: TextStyle(
                      fontFamily: 'Helvetica Neue',
                      fontSize: 32,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Lottie.asset(
                getWeatherAnimation(_weather?.mainCondition),
                width: 250,
                height: 250,
              ),
              Column(
                children: [
                  Text(
                    '${_weather?.temperature.round() ?? '--'}°C',
                    style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w200,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _weather?.mainCondition ?? "",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w300,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailedWeatherPage() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _getGradientColors(),
        ),
      ),
      child: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            // Allow PageView to handle scroll when at the top
            if (notification is ScrollUpdateNotification) {
              if (_scrollController.position.pixels <= 0 &&
                  notification.scrollDelta! < 0) {
                return false; // Let PageView handle it
              }
            }
            return false;
          },
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back hint
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(
                          0,
                          duration: Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Column(
                        children: [
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white70,
                            size: 32,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Swipe down to go back',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _weather?.cityName ?? "Loading...",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${_weather?.temperature.round() ?? '--'}°C',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w200,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        getWeatherEmoji(_weather?.mainCondition),
                        style: TextStyle(fontSize: 64),
                      ),
                    ],
                  ),
                  SizedBox(height: 30),

                  // Weather Details Grid
                  if (_details != null) ...[
                    Text(
                      'Current Conditions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 16),
                    _buildDetailsGrid(),
                    SizedBox(height: 30),
                  ],

                  // 5-Day Forecast
                  if (_forecast != null && _forecast!.isNotEmpty) ...[
                    Text(
                      '5-Day Forecast',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 16),
                    ..._forecast!
                        .map((day) => _buildForecastCard(day))
                        .toList(),
                  ],
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildDetailCard(
          'Humidity',
          '${_details!.humidity}%',
          Icons.water_drop,
        ),
        _buildDetailCard('Wind Speed', '${_details!.windSpeed} m/s', Icons.air),
        _buildDetailCard('Pressure', '${_details!.pressure} hPa', Icons.speed),
        _buildDetailCard(
          'Feels Like',
          '${_details!.feelsLike}°C',
          Icons.thermostat,
        ),
      ],
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white70, size: 28),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildForecastCard(ForecastDay day) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              day.date,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          Text(getWeatherEmoji(day.condition), style: TextStyle(fontSize: 32)),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${day.maxTemp}°',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                '${day.minTemp}°',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Color> _getGradientColors() {
    if (_weather == null) {
      return [Color(0xFF4A90E2), Color(0xFF50B7E8)];
    }

    switch (_weather!.mainCondition.toLowerCase()) {
      case 'clear':
        return [Color(0xFF4A90E2), Color(0xFF50B7E8)];
      case 'clouds':
        return [Color(0xFF6B7C93), Color(0xFF8A9BAE)];
      case 'rain':
      case 'drizzle':
        return [Color(0xFF4A5F7F), Color(0xFF5B7A9E)];
      case 'thunderstorm':
        return [Color(0xFF2C3E50), Color(0xFF3D5A80)];
      case 'snow':
        return [Color(0xFF87CEEB), Color(0xFFB0E0E6)];
      default:
        return [Color(0xFF4A90E2), Color(0xFF50B7E8)];
    }
  }
}
