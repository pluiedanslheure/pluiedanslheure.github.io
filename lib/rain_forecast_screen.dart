import 'dart:async';
import 'package:flutter/material.dart';
import 'error_view.dart';
import 'fetch_rain_data.dart';
import 'forecast_list.dart';
import 'header_info.dart';
import 'loading_view.dart';
import 'coord_inputs.dart';

class RainForecastScreen extends StatefulWidget {
  const RainForecastScreen({super.key});

  @override
  State<RainForecastScreen> createState() => _RainForecastScreenState();
}

class _RainForecastScreenState extends State<RainForecastScreen> {
  bool _loading = true;
  String? _error;
  int? altitude = 0;
  String? city = "-";
  int? rainProductAvailable = 0;
  List<Map<String, dynamic>>? forecast;

  double latitude = 48.571926; // 48.596866
  double longitude = -1.259789; // -1.252042

  @override
  void initState() {
    super.initState();
    _loadRainData();

    // Refresh automtique toutes les minutes
    Timer.periodic(const Duration(minutes: 1), (_) {
      _loadRainData();
    });
  }

  Future<void> _loadRainData() async {
    String url =
        "https://rpcache-aa.meteofrance.com/internet2018client/2.0/nowcast/rain?lat=$latitude&lon=$longitude&token=__Wj7dVSTjV9YGu1guveLyDq0g7S7TfTjaHBTPTpO0kj8__";

    try {
      setState(() {
        _error = null;
        _loading = true;
      });

      final data = await fetchRainData(url);

      setState(() {
        altitude = data["altitude"];
        city = data["name"];
        rainProductAvailable = data["rainProductAvailable"];
        forecast = data["forecast"];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onCoordsChanged(double lat, double lon) {
    setState(() {
      latitude = lat;
      longitude = lon;
    });

    // Et tu relances directement la requête
    _loadRainData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pluie dans l'heure"),
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
        backgroundColor: const Color.fromARGB(255, 183, 223, 255),
      ),
      body: Column(
        children: [
          CoordInputs(
            latitude: latitude,
            longitude: longitude,
            onChanged: _onCoordsChanged,
          ),
          HeaderInfo(
            altitude: altitude ?? 0,
            city: city ?? "-",
            rainProductAvailable: rainProductAvailable ?? 0,
          ),
          if (_loading)
            const LoadingView()
          else if (_error != null)
            ErrorView(message: _error!)
          else if (rainProductAvailable == 1)
            Expanded(child: ForecastList(forecast: forecast!)),
        ],
      ),
    );
  }
}
