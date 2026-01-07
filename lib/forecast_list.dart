import 'package:flutter/material.dart';
import './forecast_card.dart';

class ForecastList extends StatelessWidget {
  final List<Map<String, dynamic>> forecast;

  const ForecastList({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: forecast.length,
      itemBuilder: (context, index) {
        final item = forecast[index];
        return ForecastCard(
          time: item["time"],
          intensity: item["rain_intensity"],
          desc: item["rain_intensity_description"],
        );
      },
    );
  }
}
