import 'dart:math';

class HvacCalculator {
  // Room cooling/heating capacity
  static Map<String, dynamic> calculateRoom({
    required double length,
    required double width,
    required double height,
  }) {
    final volume = length * width * height;
    final floorArea = length * width;
    final wallArea = 2 * (length + width) * height;
    final totalSurface = floorArea * 2 + wallArea;

    // BTU calculation: ~25 BTU per cubic foot, converted from m3
    // Rule of thumb: 30-40 BTU per m3 for cooling
    final btuCooling = (volume * 35).round();
    final kwCooling = btuCooling / 3412.14;

    // Heating: ~40-50 BTU per m3
    final btuHeating = (volume * 45).round();
    final kwHeating = btuHeating / 3412.14;

    // Suggested AC unit size (standard sizes)
    String suggestedUnit;
    if (kwCooling <= 2.5) {
      suggestedUnit = '2.5 kW (9000 BTU)';
    } else if (kwCooling <= 3.5) {
      suggestedUnit = '3.5 kW (12000 BTU)';
    } else if (kwCooling <= 5.0) {
      suggestedUnit = '5.0 kW (18000 BTU)';
    } else if (kwCooling <= 7.0) {
      suggestedUnit = '7.0 kW (24000 BTU)';
    } else if (kwCooling <= 10.0) {
      suggestedUnit = '10.0 kW (36000 BTU)';
    } else {
      suggestedUnit = '${kwCooling.toStringAsFixed(1)} kW (${btuCooling} BTU) - system multi';
    }

    return {
      'length': length,
      'width': width,
      'height': height,
      'volume': volume,
      'floorArea': floorArea,
      'wallArea': wallArea,
      'totalSurface': totalSurface,
      'btuCooling': btuCooling,
      'kwCooling': kwCooling,
      'btuHeating': btuHeating,
      'kwHeating': kwHeating,
      'suggestedUnit': suggestedUnit,
    };
  }

  // Round pipe calculations
  static Map<String, dynamic> calculatePipeRound({
    required double diameter, // mm
    required double length, // m
    double insulationThickness = 0, // mm
  }) {
    final radiusM = diameter / 2 / 1000;
    final circumference = 2 * pi * radiusM;
    final crossSectionArea = pi * radiusM * radiusM;

    // Surface area (m2)
    final surfaceArea = circumference * length;

    // Linear meters
    final linearMeters = length;

    // With insulation
    final outerRadiusM = (diameter / 2 + insulationThickness) / 1000;
    final outerCircumference = 2 * pi * outerRadiusM;
    final insulationSurfaceArea = outerCircumference * length;

    // Volume of insulation material
    final insulationVolume = (pi * outerRadiusM * outerRadiusM - pi * radiusM * radiusM) * length;

    return {
      'diameter': diameter,
      'length': length,
      'insulationThickness': insulationThickness,
      'circumference': circumference,
      'crossSectionArea': crossSectionArea,
      'surfaceArea': surfaceArea,
      'linearMeters': linearMeters,
      'insulationSurfaceArea': insulationSurfaceArea,
      'insulationVolume': insulationVolume,
    };
  }

  // Rectangular duct calculations
  static Map<String, dynamic> calculateDuctRect({
    required double widthMm, // mm
    required double heightMm, // mm
    required double length, // m
    double insulationThickness = 0, // mm
  }) {
    final widthM = widthMm / 1000;
    final heightM = heightMm / 1000;

    final perimeter = 2 * (widthM + heightM);
    final crossSectionArea = widthM * heightM;

    // Surface area (m2)
    final surfaceArea = perimeter * length;

    // Linear meters
    final linearMeters = length;

    // Equivalent round diameter (for airflow calculations)
    final equivalentDiameter = 1.3 * pow(widthM * heightM, 0.625) / pow(widthM + heightM, 0.25);

    // With insulation
    final outerWidthM = widthM + 2 * insulationThickness / 1000;
    final outerHeightM = heightM + 2 * insulationThickness / 1000;
    final outerPerimeter = 2 * (outerWidthM + outerHeightM);
    final insulationSurfaceArea = outerPerimeter * length;

    final insulationVolume = (outerWidthM * outerHeightM - widthM * heightM) * length;

    return {
      'width': widthMm,
      'height': heightMm,
      'length': length,
      'insulationThickness': insulationThickness,
      'perimeter': perimeter,
      'crossSectionArea': crossSectionArea,
      'surfaceArea': surfaceArea,
      'linearMeters': linearMeters,
      'equivalentDiameter': equivalentDiameter,
      'insulationSurfaceArea': insulationSurfaceArea,
      'insulationVolume': insulationVolume,
    };
  }

  // GPS distance (Haversine formula)
  static double gpsDistance(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000.0; // Earth radius in meters
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _toRad(double deg) => deg * pi / 180;
}