import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class CoordInputs extends StatefulWidget {
  final double latitude;
  final double longitude;

  final void Function(double lat, double lon) onChanged;

  const CoordInputs({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onChanged,
  });

  @override
  State<CoordInputs> createState() => _CoordInputsState();
}

class _CoordInputsState extends State<CoordInputs> {
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lonController = TextEditingController();

  Timer? _locationTimer;
  bool _autoUpdate = true;
  bool _isUpdating = false; // shows the spinning loader
  DateTime? _lastUpdate; // timestamp
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _latController.text = widget.latitude.toStringAsFixed(6);
    _lonController.text = widget.longitude.toStringAsFixed(6);
    _startLocationPolling();
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    _latController.dispose();
    _lonController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _startLocationPolling() {
    if (_autoUpdate) {
      _updateLocation();
      _locationTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => _updateLocation(),
      );
    }
  }

  void _restartPolling() {
    _locationTimer?.cancel();
    if (_autoUpdate) _startLocationPolling();
  }

  Future<void> _updateLocation() async {
    setState(() => _isUpdating = true);

    try {
      final position = await _getCurrentPosition();

      setState(() {
        _latController.text = position.latitude.toStringAsFixed(6);
        _lonController.text = position.longitude.toStringAsFixed(6);
        _lastUpdate = DateTime.now();
      });

      widget.onChanged(position.latitude, position.longitude);
    } catch (e) {
      debugPrint("Location update error: $e");
    }

    setState(() => _isUpdating = false);
  }

  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services disabled');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission denied');
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );
  }

  void _onTextChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 800), () {
      final lat = double.tryParse(_latController.text);
      final lon = double.tryParse(_lonController.text);
      if (lat != null && lon != null) {
        widget.onChanged(lat, lon);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -------------------------------------------------
            // LEFT SIDE : LAT / LON INPUTS
            // -------------------------------------------------
            Expanded(
              child: Column(
                children: [
                  TextField(
                    controller: _latController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Latitude"),
                    onChanged: (_) => _onTextChanged(),
                    enabled: !_autoUpdate,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _lonController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Longitude"),
                    onChanged: (_) => _onTextChanged(),
                    enabled: !_autoUpdate,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // -------------------------------------------------
            // RIGHT SIDE : AUTOMATIC SWITCH
            // -------------------------------------------------
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text("Auto", style: TextStyle(fontSize: 12)),
                Switch(
                  value: _autoUpdate,
                  onChanged: (v) {
                    setState(() => _autoUpdate = v);
                    _restartPolling();
                  },
                ),
                const SizedBox(height: 10),

                // -----------------------------------------------------
                // SPINNER + LAST UPDATE TIMESTAMP
                // -----------------------------------------------------
                Row(
                  children: [
                    if (_isUpdating)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),

                    if (_isUpdating) const SizedBox(width: 8),

                    Text(
                      _lastUpdate == null
                          ? "Not yet"
                          : _formatTime(_lastUpdate!),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return "${dt.hour.toString().padLeft(2, '0')}:"
        "${dt.minute.toString().padLeft(2, '0')}";
  }
}
