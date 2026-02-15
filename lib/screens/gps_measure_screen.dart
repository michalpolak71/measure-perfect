import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../models/measurement.dart';
import '../models/hvac_calculator.dart';

class GpsMeasureScreen extends StatefulWidget {
  const GpsMeasureScreen({super.key});

  @override
  State<GpsMeasureScreen> createState() => _GpsMeasureScreenState();
}

class _GpsMeasureScreenState extends State<GpsMeasureScreen> {
  Position? _pointA;
  Position? _pointB;
  double? _distance;
  bool _loading = false;
  String _status = 'Nacisnij przycisk aby ustawic punkt A';
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _status = 'Wlacz uslugi lokalizacji w ustawieniach');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _status = 'Brak uprawnien do lokalizacji');
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() => _status = 'Lokalizacja zablokowana. Zmien w ustawieniach.');
      return;
    }

    setState(() {
      _permissionGranted = true;
      _status = 'Nacisnij przycisk aby ustawic punkt A';
    });
  }

  Future<Position> _getHighAccuracyPosition() async {
    // Take 3 readings and pick best accuracy
    Position best = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 10),
      ),
    );

    for (int i = 0; i < 2; i++) {
      await Future.delayed(const Duration(milliseconds: 500));
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 5),
        ),
      );
      if (pos.accuracy < best.accuracy) {
        best = pos;
      }
    }
    return best;
  }

  Future<void> _setPointA() async {
    setState(() {
      _loading = true;
      _status = 'Odczytuje GPS... czekaj';
      _pointB = null;
      _distance = null;
    });

    try {
      final pos = await _getHighAccuracyPosition();
      HapticFeedback.mediumImpact();
      setState(() {
        _pointA = pos;
        _loading = false;
        _status = 'Punkt A ustawiony! (dokladnosc: ${pos.accuracy.toStringAsFixed(1)}m)\nIdz do punktu B i nacisnij przycisk.';
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _status = 'Blad GPS: $e';
      });
    }
  }

  Future<void> _setPointB() async {
    if (_pointA == null) return;

    setState(() {
      _loading = true;
      _status = 'Odczytuje GPS... czekaj';
    });

    try {
      final pos = await _getHighAccuracyPosition();
      HapticFeedback.heavyImpact();

      final dist = HvacCalculator.gpsDistance(
        _pointA!.latitude, _pointA!.longitude,
        pos.latitude, pos.longitude,
      );

      setState(() {
        _pointB = pos;
        _distance = dist;
        _loading = false;
        _status = 'Pomiar gotowy!';
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _status = 'Blad GPS: $e';
      });
    }
  }

  String _formatDistance(double meters) {
    if (meters < 1) return '${(meters * 100).toStringAsFixed(1)} cm';
    if (meters < 1000) return '${meters.toStringAsFixed(2)} m';
    return '${(meters / 1000).toStringAsFixed(3)} km';
  }

  void _saveMeasurement() {
    if (_pointA == null || _pointB == null || _distance == null) return;

    final measurement = Measurement(
      type: MeasurementType.gpsDistance,
      data: {
        'distance': _distance,
        'pointA': GpsPoint(lat: _pointA!.latitude, lon: _pointA!.longitude, accuracy: _pointA!.accuracy).toJson(),
        'pointB': GpsPoint(lat: _pointB!.latitude, lon: _pointB!.longitude, accuracy: _pointB!.accuracy).toJson(),
      },
    );

    Navigator.of(context).pop(measurement);
  }

  void _reset() {
    setState(() {
      _pointA = null;
      _pointB = null;
      _distance = null;
      _status = 'Nacisnij przycisk aby ustawic punkt A';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('GPS Measure', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Column(
                children: [
                  Icon(
                    _distance != null ? Icons.check_circle : Icons.my_location,
                    size: 48,
                    color: _distance != null ? Colors.green : const Color(0xFF1565C0),
                  ),
                  const SizedBox(height: 12),
                  Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Point A info
            if (_pointA != null)
              _PointCard(
                label: 'Punkt A',
                lat: _pointA!.latitude,
                lon: _pointA!.longitude,
                accuracy: _pointA!.accuracy,
                color: Colors.blue,
              ),

            if (_pointA != null) const SizedBox(height: 12),

            // Point B info
            if (_pointB != null)
              _PointCard(
                label: 'Punkt B',
                lat: _pointB!.latitude,
                lon: _pointB!.longitude,
                accuracy: _pointB!.accuracy,
                color: Colors.orange,
              ),

            const SizedBox(height: 20),

            // Distance result
            if (_distance != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('ODLEGLOSC', style: TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 2)),
                    const SizedBox(height: 8),
                    Text(
                      _formatDistance(_distance!),
                      style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Dokladnosc: A=${_pointA!.accuracy.toStringAsFixed(1)}m  B=${_pointB!.accuracy.toStringAsFixed(1)}m',
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Action buttons
            if (_loading)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Szukam sygnalu GPS...', style: TextStyle(color: Colors.grey)),
                ],
              )
            else if (_distance != null)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveMeasurement,
                      icon: const Icon(Icons.save),
                      label: const Text('Zapisz', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Nowy', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              )
            else if (_pointA == null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _permissionGranted ? _setPointA : _checkPermission,
                  icon: const Icon(Icons.location_on, size: 28),
                  label: Text(
                    _permissionGranted ? 'Ustaw punkt A' : 'Przyznaj lokalizacje',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _setPointB,
                  icon: const Icon(Icons.location_on, size: 28),
                  label: const Text('Ustaw punkt B', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PointCard extends StatelessWidget {
  final String label;
  final double lat;
  final double lon;
  final double accuracy;
  final Color color;

  const _PointCard({required this.label, required this.lat, required this.lon, required this.accuracy, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.location_on, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                Text('${lat.toStringAsFixed(7)}, ${lon.toStringAsFixed(7)}',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                Text('Dokladnosc: ${accuracy.toStringAsFixed(1)} m',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}