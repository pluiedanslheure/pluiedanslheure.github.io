import 'package:flutter/material.dart';
import 'rain_forecast_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pluie dans l\'heure',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const RainForecastScreen(),
    );
  }
}
