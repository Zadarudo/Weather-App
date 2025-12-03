import 'package:flutter/material.dart';
import 'package:weather_app/pages/weather_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherPage(),
      theme: ThemeData(
        fontFamily: 'Helvetica Neue',
        textTheme: TextTheme(
          bodyLarge: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
        )
        
      ),
    );
  }
}
