import 'parameter_table.dart';

class RiverCalculation {
  final String id;
  final ParameterTable parameterTable;
  double waterLevel;
  double flowRate;
  bool isExpanded;

  RiverCalculation({
    required this.id,
    required this.parameterTable,
    required this.waterLevel,
    required this.flowRate,
    this.isExpanded = true,
  });

  RiverCalculation copyWith({
    double? waterLevel,
    double? flowRate,
    bool? isExpanded,
  }) {
    return RiverCalculation(
      id: id,
      parameterTable: parameterTable,
      waterLevel: waterLevel ?? this.waterLevel,
      flowRate: flowRate ?? this.flowRate,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}

// 新增：详细的流速仪法计算结果实体
class VelocityFlowResult {
  final double totalFlow;
  final double averageVelocity;
  final double crossSectionArea;
  final double waterSurfaceWidth;
  final double maxVelocity;
  final double averageDepth;
  final double maxDepth;
  final List<double> sectionFlows;
  final List<double> sectionAreas;

  // 新增字段用于详细计算过程
  final List<double> pointVelocities; // 测点流速
  final List<double> sectionAverageVelocities; // 部分平均流速
  final List<double> sectionAverageDepths; // 部分平均水深
  final List<double> sectionWidths; // 部分间距
  final List<double> depths; // 各垂线水深
  final List<double> distances; // 各垂线起点距

  VelocityFlowResult({
    required this.totalFlow,
    required this.averageVelocity,
    required this.crossSectionArea,
    required this.waterSurfaceWidth,
    required this.maxVelocity,
    required this.averageDepth,
    required this.maxDepth,
    required this.sectionFlows,
    required this.sectionAreas,
    required this.pointVelocities,
    required this.sectionAverageVelocities,
    required this.sectionAverageDepths,
    required this.sectionWidths,
    required this.depths,
    required this.distances,
  });
}