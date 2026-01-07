import 'package:flutter/material.dart';

class HeaderInfo extends StatelessWidget {
  final int altitude;
  final String city;
  final int rainProductAvailable;

  const HeaderInfo({
    super.key,
    required this.altitude,
    required this.city,
    required this.rainProductAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final produit = rainProductAvailable == 1 ? "Oui" : "Non";
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Ville : $city", style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            Text(
              "Altitude : $altitude m",
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              "Prévisions disponibles : $produit",
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
