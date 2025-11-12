class VerticalLine {
  final String lineNumber;
  final double startDistance;
  final double waterDepth;
  final double pointVelocity;
  final DateTime? measurementTime;
  final double? waterLevel;
  final double? riverbedElevation;
  final String? velocityPosition;
  final double? pointDepth;
  final VelocityData? velocityData;
  final bool isDry;

  const VerticalLine({
    required this.lineNumber,
    required this.startDistance,
    required this.waterDepth,
    this.pointVelocity = 0.0,
    this.measurementTime,
    this.waterLevel,
    this.riverbedElevation,
    this.velocityPosition,
    this.pointDepth,
    this.velocityData,
    this.isDry = false,
  });

  // 添加缺失的getter方法
  double get depth => waterDepth;
  double get distance => startDistance;
  int? get revolutionCount => velocityData?.totalRevolutions;
  double? get duration => velocityData?.totalTime;

  // 原有方法保持不变
  bool get isValidMeasurement {
    if (isDry) return false;
    if (waterDepth <= 0) return false;
    if (velocityData == null) return false;
    return true;
  }

  bool get requiresMeasurement {
    if (isDry) return false;
    if (waterDepth <= 0) return false;
    return velocityData == null;
  }

  VerticalLine copyWith({
    String? lineNumber,
    double? startDistance,
    double? waterDepth,
    double? pointVelocity,
    DateTime? measurementTime,
    double? waterLevel,
    double? riverbedElevation,
    String? velocityPosition,
    double? pointDepth,
    VelocityData? velocityData,
    bool? isDry,
  }) {
    return VerticalLine(
      lineNumber: lineNumber ?? this.lineNumber,
      startDistance: startDistance ?? this.startDistance,
      waterDepth: waterDepth ?? this.waterDepth,
      pointVelocity: pointVelocity ?? this.pointVelocity,
      measurementTime: measurementTime ?? this.measurementTime,
      waterLevel: waterLevel ?? this.waterLevel,
      riverbedElevation: riverbedElevation ?? this.riverbedElevation,
      velocityPosition: velocityPosition ?? this.velocityPosition,
      pointDepth: pointDepth ?? this.pointDepth,
      velocityData: velocityData ?? this.velocityData,
      isDry: isDry ?? this.isDry,
    );
  }

  factory VerticalLine.dryPoint({
    required String lineNumber,
    required double startDistance,
    double waterDepth = 0.0,
  }) {
    return VerticalLine(
      lineNumber: lineNumber,
      startDistance: startDistance,
      waterDepth: waterDepth,
      isDry: true,
      pointVelocity: 0.0,
    );
  }
}