import 'package:flutter/material.dart';

class ForecastCard extends StatelessWidget {
  final DateTime time;
  final int intensity;
  final String desc;

  const ForecastCard({
    super.key,
    required this.time,
    required this.intensity,
    required this.desc,
  });

  Color getIntensityColor(int intensity) {
    if (intensity == 1) return Colors.green; // sec
    if (intensity == 2) return Colors.yellow; // faible
    return Colors.blue; // pluie modérée/forte
  }

  // Retourne une icône en fonction de l'intensité pluie
  IconData getIntensityIcon(int intensity) {
    if (intensity == 1) return Icons.wb_sunny;
    if (intensity == 2) return Icons.grain; // gouttes légères
    return Icons.beach_access; // pluie
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: getIntensityColor(intensity),
      child: ListTile(
        leading: Icon(
          getIntensityIcon(intensity),
          color: Colors.white,
          size: 24,
        ),
        title: Text(
          "${(time.hour + 2).toString().padLeft(2, '0')}:"
          "${time.minute.toString().padLeft(2, '0')}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Text(desc, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
