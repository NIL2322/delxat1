class ChannelFlowData {
  final String? instrumentNumber;
  final String? velocityFormula;
  final DateTime measureTime;
  final List<MeasurementPoint> points;
  final double waterLevel;
  final double? waterTemperature;
  final String? observer;
  final String? calculator;
  final String? location;

  ChannelFlowData({
    this.instrumentNumber,
    this.velocityFormula,
    required this.measureTime,
    required this.points,
    required this.waterLevel,
    this.waterTemperature,
    this.observer,
    this.calculator,
    this.location,
  });

  // 计算总流量
  double get totalFlow {
    return points.fold(0.0, (sum, point) => sum + (point.partialFlow ?? 0));
  }

  // 计算水道断面面积
  double get channelArea {
    return points.fold(0.0, (sum, point) => sum + (point.sectionArea ?? 0));
  }

  // 计算平均水深
  double get averageDepth {
    final validPoints = points.where((p) => p.depth != null && p.depth! > 0).toList();
    if (validPoints.isEmpty) return 0;
    return validPoints.map((p) => p.depth!).reduce((a, b) => a + b) / validPoints.length;
  }

  // 计算水面宽
  double get waterSurfaceWidth {
    if (points.length < 2) return 0;
    final validPoints = points.where((p) => p.startingDistance != null).toList();
    if (validPoints.length < 2) return 0;
    return validPoints.last.startingDistance - validPoints.first.startingDistance;
  }

  // 获取最大水深
  double get maxDepth {
    final validPoints = points.where((p) => p.depth != null).toList();
    if (validPoints.isEmpty) return 0;
    return validPoints.map((p) => p.depth!).reduce((a, b) => a > b ? a : b);
  }

  // 获取最大测点流速
  double get maxPointVelocity {
    final validPoints = points.where((p) => p.pointVelocity != null).toList();
    if (validPoints.isEmpty) return 0;
    return validPoints.map((p) => p.pointVelocity!).reduce((a, b) => a > b ? a : b);
  }
}

class MeasurementPoint {
  final int pointNumber;
  final double startingDistance; // 起点距
  final double? depth; // 水深
  final double? velocity; // 流速
  final String? instrumentPosition; // 仪器位置
  final int? totalRotations;
  final int? totalTime;
  final double? pointVelocity;
  final double? verticalAverageVelocity;
  final double? partialAverageVelocity;
  final double? sectionArea;
  final double? partialFlow;

  MeasurementPoint({
    required this.pointNumber,
    required this.startingDistance,
    this.depth,
    this.velocity,
    this.instrumentPosition,
    this.totalRotations,
    this.totalTime,
    this.pointVelocity,
    this.verticalAverageVelocity,
    this.partialAverageVelocity,
    this.sectionArea,
    this.partialFlow,
  });

  MeasurementPoint copyWith({
    int? pointNumber,
    double? startingDistance,
    double? depth,
    double? velocity,
    String? instrumentPosition,
    int? totalRotations,
    int? totalTime,
    double? pointVelocity,
    double? verticalAverageVelocity,
    double? partialAverageVelocity,
    double? sectionArea,
    double? partialFlow,
  }) {
    return MeasurementPoint(
      pointNumber: pointNumber ?? this.pointNumber,
      startingDistance: startingDistance ?? this.startingDistance,
      depth: depth ?? this.depth,
      velocity: velocity ?? this.velocity,
      instrumentPosition: instrumentPosition ?? this.instrumentPosition,
      totalRotations: totalRotations ?? this.totalRotations,
      totalTime: totalTime ?? this.totalTime,
      pointVelocity: pointVelocity ?? this.pointVelocity,
      verticalAverageVelocity: verticalAverageVelocity ?? this.verticalAverageVelocity,
      partialAverageVelocity: partialAverageVelocity ?? this.partialAverageVelocity,
      sectionArea: sectionArea ?? this.sectionArea,
      partialFlow: partialFlow ?? this.partialFlow,
    );
  }

  // 安全访问方法
  double get safeDepth => depth ?? 0.0;
  double get safeStartingDistance => startingDistance;
  int get safeTotalRotations => totalRotations ?? 0;
  int get safeTotalTime => totalTime ?? 1;
  double get safePointVelocity => pointVelocity ?? 0.0;
  double get safeVerticalAverageVelocity => verticalAverageVelocity ?? 0.0;
  double get safePartialAverageVelocity => partialAverageVelocity ?? 0.0;
  double get safeSectionArea => sectionArea ?? 0.0;
  double get safePartialFlow => partialFlow ?? 0.0;
}