import 'package:equatable/equatable.dart';
import 'velocity_formula.dart';
import 'vertical_line.dart';

class FlowMeasurement extends Equatable {
  final DateTime startTime;
  final DateTime endTime;
  final List<VerticalLine> verticalLines;
  final double totalFlow;
  final double crossSectionArea;
  final double averageVelocity;
  final double waterLevel;
  final VelocityFormula currentFormula;
  final double waterWidth;
  final double averageDepth;
  final double maxDepth;
  final double maxVelocity;

  const FlowMeasurement({
    required this.startTime,
    required this.endTime,
    required this.verticalLines,
    required this.totalFlow,
    required this.crossSectionArea,
    required this.averageVelocity,
    required this.waterLevel,
    required this.currentFormula,
    this.waterWidth = 0.0,
    this.averageDepth = 0.0,
    this.maxDepth = 0.0,
    this.maxVelocity = 0.0,
  });

  @override
  List<Object?> get props => [
    startTime,
    endTime,
    verticalLines,
    totalFlow,
    crossSectionArea,
    averageVelocity,
    waterLevel,
    currentFormula,
    waterWidth,
    averageDepth,
    maxDepth,
    maxVelocity,
  ];
}