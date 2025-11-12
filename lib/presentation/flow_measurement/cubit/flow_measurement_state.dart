import 'package:equatable/equatable.dart';
import '../../../domain/entities/flow_measurement.dart';
import '../../../../domain/entities/velocity_formula.dart';
import '../../../domain/entities/vertical_line.dart';

abstract class FlowMeasurementState extends Equatable {
  const FlowMeasurementState();

  @override
  List<Object> get props => [];
}

class FlowMeasurementInitial extends FlowMeasurementState {}

class FlowMeasurementLoaded extends FlowMeasurementState {
  final List<VerticalLine> verticalLines;
  final VelocityFormula currentFormula;
  final Map<String, double> formulaVariables;
  final double waterLevel;

  const FlowMeasurementLoaded({
    required this.verticalLines,
    required this.currentFormula,
    required this.formulaVariables,
    required this.waterLevel,
  });

  FlowMeasurementLoaded copyWith({
    List<VerticalLine>? verticalLines,
    VelocityFormula? currentFormula,
    Map<String, double>? formulaVariables,
    double? waterLevel,
  }) {
    return FlowMeasurementLoaded(
      verticalLines: verticalLines ?? this.verticalLines,
      currentFormula: currentFormula ?? this.currentFormula,
      formulaVariables: formulaVariables ?? this.formulaVariables,
      waterLevel: waterLevel ?? this.waterLevel,
    );
  }

  @override
  List<Object> get props => [verticalLines, currentFormula, formulaVariables, waterLevel];
}

class FlowMeasurementCalculated extends FlowMeasurementState {
  final List<VerticalLine> verticalLines;
  final VelocityFormula currentFormula;
  final Map<String, double> formulaVariables;
  final double waterLevel;
  final FlowMeasurement measurementResult;

  const FlowMeasurementCalculated({
    required this.verticalLines,
    required this.currentFormula,
    required this.formulaVariables,
    required this.waterLevel,
    required this.measurementResult,
  });

  @override
  List<Object> get props => [verticalLines, currentFormula, formulaVariables, waterLevel, measurementResult];
}

class FlowMeasurementError extends FlowMeasurementState {
  final String message;

  const FlowMeasurementError(this.message);

  @override
  List<Object> get props => [message];
}