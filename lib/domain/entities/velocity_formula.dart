import 'package:equatable/equatable.dart';

class FormulaVariable extends Equatable {
  final String symbol;
  final String name;
  final double defaultValue;
  final String unit;
  final String description;

  const FormulaVariable({
    required this.symbol,
    required this.name,
    required this.defaultValue,
    required this.unit,
    this.description = '',
  });

  FormulaVariable copyWith({
    String? symbol,
    String? name,
    double? defaultValue,
    String? unit,
    String? description,
  }) {
    return FormulaVariable(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      defaultValue: defaultValue ?? this.defaultValue,
      unit: unit ?? this.unit,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'symbol': symbol,
      'name': name,
      'defaultValue': defaultValue,
      'unit': unit,
      'description': description,
    };
  }

  factory FormulaVariable.fromMap(Map<String, dynamic> map) {
    return FormulaVariable(
      symbol: map['symbol'] ?? '',
      name: map['name'] ?? '',
      defaultValue: (map['defaultValue'] as num?)?.toDouble() ?? 0.0,
      unit: map['unit'] ?? '',
      description: map['description'] ?? '',
    );
  }

  @override
  List<Object?> get props => [symbol, name, defaultValue, unit, description];
}

class VelocityFormula extends Equatable {
  final String id;
  final String name;
  final String formula;
  final String displayName;
  final List<FormulaVariable> variables;
  final String description;
  final bool isCustom; // 新增：标识是否为自定义公式

  const VelocityFormula({
    required this.id,
    required this.name,
    required this.formula,
    required this.displayName,
    required this.variables,
    this.description = '',
    this.isCustom = false, // 默认不是自定义公式
  });

  VelocityFormula copyWith({
    String? id,
    String? name,
    String? formula,
    String? displayName,
    List<FormulaVariable>? variables,
    String? description,
    bool? isCustom,
  }) {
    return VelocityFormula(
      id: id ?? this.id,
      name: name ?? this.name,
      formula: formula ?? this.formula,
      displayName: displayName ?? this.displayName,
      variables: variables ?? this.variables,
      description: description ?? this.description,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'formula': formula,
      'displayName': displayName,
      'variables': variables.map((v) => v.toMap()).toList(),
      'description': description,
      'isCustom': isCustom,
    };
  }

  factory VelocityFormula.fromMap(Map<String, dynamic> map) {
    return VelocityFormula(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      formula: map['formula'] ?? '',
      displayName: map['displayName'] ?? '',
      variables: (map['variables'] as List<dynamic>?)
          ?.map((v) => FormulaVariable.fromMap(Map<String, dynamic>.from(v)))
          .toList() ??
          [],
      description: map['description'] ?? '',
      isCustom: map['isCustom'] ?? false,
    );
  }

  @override
  List<Object?> get props => [id, name, formula, displayName, variables, description, isCustom];
}