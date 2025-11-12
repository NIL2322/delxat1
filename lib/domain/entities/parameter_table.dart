import 'package:equatable/equatable.dart';

class ParameterTable extends Equatable {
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

  @override
  List<Object?> get props => [id, riverName, riverCode, effectiveDate, points, description];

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

class ParameterPoint extends Equatable {
  final double waterLevel;
  final double flowRate;

  const ParameterPoint({
    required this.waterLevel,
    required this.flowRate,
  });

  @override
  List<Object> get props => [waterLevel, flowRate];
}