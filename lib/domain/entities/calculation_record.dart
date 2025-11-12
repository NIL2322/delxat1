import 'package:equatable/equatable.dart';

class CalculationRecord extends Equatable {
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

  @override
  List<Object?> get props => [id, riverName, riverCode, waterLevel, flowRate, timestamp, notes];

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