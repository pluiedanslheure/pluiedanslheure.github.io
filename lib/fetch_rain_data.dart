import 'dart:convert';
import 'package:http/http.dart' as http;

/// Effectue l'appel HTTP et retourne un Map contenant :
/// - altitude
/// - rainProductAvailable
/// - forecast (list)
Future<Map<String, dynamic>> fetchRainData(String url) async {
  final response = await http.get(Uri.parse(url));

  if (response.statusCode != 200) {
    throw Exception("Erreur API: ${response.statusCode}");
  }

  final jsonData = json.decode(response.body);

  try {
    final props = jsonData["properties"];

    final altitude = props["altitude"];
    final name = props["name"];
    final rainProductAvailable = props["rain_product_available"];

    // Parsing de la liste forecast
    final forecast = (props["forecast"] as List).map((item) {
      return {
        "time": DateTime.parse(item["time"]),
        "rain_intensity": item["rain_intensity"],
        "rain_intensity_description": item["rain_intensity_description"],
      };
    }).toList();

    return {
      "altitude": altitude,
      "name": name,
      "rainProductAvailable": rainProductAvailable,
      "forecast": forecast,
    };
  } catch (e) {
    return {
      "altitude": 0,
      "name": "Inconnue",
      "rainProductAvailable": 0,
      "forecast": null,
    };
  }
}
