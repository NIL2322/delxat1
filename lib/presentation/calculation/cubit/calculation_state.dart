import 'package:equatable/equatable.dart';

// 如果实体类文件不存在，先在这里定义简单版本
class ParameterTable {
  final int? id;
  final String riverName;
  final String riverCode;
  final DateTime effectiveDate;
  final List<ParameterPoint> points;
  final String? description;

  const ParameterTable({
    this.id,
    required this.riverName,
    required this.riverCode,
    required this.effectiveDate,
    required this.points,
    this.description,
  });

  ParameterTable copyWith({
    int? id,
    String? riverName,
    String? riverCode,
    DateTime? effectiveDate,
    List<ParameterPoint>? points,
    String? description,
  }) {
    return ParameterTable(
      id: id ?? this.id,
      riverName: riverName ?? this.riverName,
      riverCode: riverCode ?? this.riverCode,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      points: points ?? this.points,
      description: description ?? this.description,
    );
  }
}

class ParameterPoint {
  final double waterLevel;
  final double flowRate;

  const ParameterPoint({
    required this.waterLevel,
    required this.flowRate,
  });
}

class CalculationRecord {
  final int? id;
  final String riverName;
  final String riverCode;
  final double waterLevel;
  final double flowRate;
  final DateTime timestamp;
  final String? notes;

  const CalculationRecord({
    this.id,
    required this.riverName,
    required this.riverCode,
    required this.waterLevel,
    required this.flowRate,
    required this.timestamp,
    this.notes,
  });

  CalculationRecord copyWith({
    int? id,
    String? riverName,
    String? riverCode,
    double? waterLevel,
    double? flowRate,
    DateTime? timestamp,
    String? notes,
  }) {
    return CalculationRecord(
      id: id ?? this.id,
      riverName: riverName ?? this.riverName,
      riverCode: riverCode ?? this.riverCode,
      waterLevel: waterLevel ?? this.waterLevel,
      flowRate: flowRate ?? this.flowRate,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
    );
  }
}

// 状态类
abstract class CalculationState extends Equatable {
  const CalculationState();

  @override
  List<Object> get props => [];
}

class CalculationInitial extends CalculationState {}

class CalculationLoading extends CalculationState {}

class CalculationLoaded extends CalculationState {
  final List<ParameterTable> parameterTables;
  final ParameterTable? selectedTable;
  final double? currentWaterLevel;
  final double? currentFlowRate;
  final CalculationRecord? lastCalculation;

  const CalculationLoaded({
    required this.parameterTables,
    this.selectedTable,
    this.currentWaterLevel,
    this.currentFlowRate,
    this.lastCalculation,
  });

  CalculationLoaded copyWith({
    List<ParameterTable>? parameterTables,
    ParameterTable? selectedTable,
    double? currentWaterLevel,
    double? currentFlowRate,
    CalculationRecord? lastCalculation,
  }) {
    return CalculationLoaded(
      parameterTables: parameterTables ?? this.parameterTables,
      selectedTable: selectedTable ?? this.selectedTable,
      currentWaterLevel: currentWaterLevel ?? this.currentWaterLevel,
      currentFlowRate: currentFlowRate ?? this.currentFlowRate,
      lastCalculation: lastCalculation ?? this.lastCalculation,
    );
  }

  @override
  List<Object> get props => [
    parameterTables,
    if (selectedTable != null) selectedTable!,
    if (currentWaterLevel != null) currentWaterLevel!,
    if (currentFlowRate != null) currentFlowRate!,
    if (lastCalculation != null) lastCalculation!,
  ];
}

class CalculationError extends CalculationState {
  final String message;

  const CalculationError({required this.message});

  @override
  List<Object> get props => [message];
}