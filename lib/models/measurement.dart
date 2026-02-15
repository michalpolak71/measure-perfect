import 'package:intl/intl.dart';

enum MeasurementType { gpsDistance, room, pipeRound, ductRect }

class GpsPoint {
  final double lat;
  final double lon;
  final double accuracy;
  final DateTime timestamp;

  GpsPoint({required this.lat, required this.lon, this.accuracy = 0, DateTime? timestamp})
      : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {'lat': lat, 'lon': lon, 'accuracy': accuracy, 'timestamp': timestamp.toIso8601String()};

  factory GpsPoint.fromJson(Map<String, dynamic> json) => GpsPoint(
        lat: json['lat'] as double,
        lon: json['lon'] as double,
        accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class Measurement {
  final String id;
  final MeasurementType type;
  final DateTime createdAt;
  final String? note;
  final Map<String, dynamic> data;

  Measurement({String? id, required this.type, required this.data, this.note, DateTime? createdAt})
      : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  String get title {
    switch (type) {
      case MeasurementType.gpsDistance:
        return 'GPS: ${formattedResult}';
      case MeasurementType.room:
        return 'Pomieszczenie: ${formattedResult}';
      case MeasurementType.pipeRound:
        return 'Rura: ${formattedResult}';
      case MeasurementType.ductRect:
        return 'Kanal: ${formattedResult}';
    }
  }

  String get formattedResult {
    switch (type) {
      case MeasurementType.gpsDistance:
        final dist = data['distance'] as double? ?? 0;
        if (dist < 1) return '${(dist * 100).toStringAsFixed(1)} cm';
        if (dist < 1000) return '${dist.toStringAsFixed(2)} m';
        return '${(dist / 1000).toStringAsFixed(3)} km';
      case MeasurementType.room:
        final vol = data['volume'] as double? ?? 0;
        return '${vol.toStringAsFixed(1)} m3';
      case MeasurementType.pipeRound:
        final area = data['surfaceArea'] as double? ?? 0;
        return '${area.toStringAsFixed(2)} m2';
      case MeasurementType.ductRect:
        final area = data['surfaceArea'] as double? ?? 0;
        return '${area.toStringAsFixed(2)} m2';
    }
  }

  String get formattedDate => DateFormat('dd.MM.yyyy HH:mm').format(createdAt);

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'data': data,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Measurement.fromJson(Map<String, dynamic> json) => Measurement(
        id: json['id'] as String,
        type: MeasurementType.values.byName(json['type'] as String),
        data: Map<String, dynamic>.from(json['data'] as Map),
        note: json['note'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}