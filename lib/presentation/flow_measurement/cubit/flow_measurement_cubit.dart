import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../domain/entities/flow_measurement.dart';
import '../../../../domain/entities/velocity_formula.dart';
import '../../../../domain/entities/vertical_line.dart';
import '../../../../domain/services/calculation_service.dart';
import '../../../../domain/services/formula_library.dart';

abstract class FlowMeasurementState extends Equatable {
  const FlowMeasurementState();

  @override
  List<Object?> get props => [];
}

class FlowMeasurementInitial extends FlowMeasurementState {}

class FlowMeasurementLoaded extends FlowMeasurementState {
  final List<VerticalLine> verticalLines;
  final double waterLevel;
  final VelocityFormula currentFormula;
  final Map<String, double> formulaVariables;
  final FlowMeasurement? lastCalculation;

  const FlowMeasurementLoaded({
    required this.verticalLines,
    required this.waterLevel,
    required this.currentFormula,
    required this.formulaVariables,
    this.lastCalculation,
  });

  @override
  List<Object?> get props => [
    verticalLines,
    waterLevel,
    currentFormula,
    formulaVariables,
    lastCalculation,
  ];

  FlowMeasurementLoaded copyWith({
    List<VerticalLine>? verticalLines,
    double? waterLevel,
    VelocityFormula? currentFormula,
    Map<String, double>? formulaVariables,
    FlowMeasurement? lastCalculation,
  }) {
    return FlowMeasurementLoaded(
      verticalLines: verticalLines ?? this.verticalLines,
      waterLevel: waterLevel ?? this.waterLevel,
      currentFormula: currentFormula ?? this.currentFormula,
      formulaVariables: formulaVariables ?? this.formulaVariables,
      lastCalculation: lastCalculation ?? this.lastCalculation,
    );
  }
}

class FlowMeasurementCalculated extends FlowMeasurementState {
  final FlowMeasurement result;
  final VelocityFormula currentFormula;
  final Map<String, double> formulaVariables;

  const FlowMeasurementCalculated({
    required this.result,
    required this.currentFormula,
    required this.formulaVariables,
  });

  @override
  List<Object?> get props => [result, currentFormula, formulaVariables];
}

class FlowMeasurementError extends FlowMeasurementState {
  final String message;

  const FlowMeasurementError(this.message);

  @override
  List<Object?> get props => [message];
}

class FlowMeasurementCubit extends Cubit<FlowMeasurementState> {
  FlowMeasurementCubit() : super(FlowMeasurementInitial()) {
    // 初始化状态
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // 获取所有公式，确保能正确加载
      final allFormulas = await FormulaLibrary.getAllFormulas();
      final defaultFormula = allFormulas.isNotEmpty
          ? allFormulas.first
          : FormulaLibrary.predefinedFormulas.first;

      final defaultVariables = CalculationService.getDefaultFormulaVariables(defaultFormula);

      emit(FlowMeasurementLoaded(
        verticalLines: [],
        waterLevel: 0.0,
        currentFormula: defaultFormula,
        formulaVariables: defaultVariables,
      ));
    } catch (e) {
      emit(FlowMeasurementError('初始化失败: $e'));
    }
  }

  // 设置当前公式
  void setCurrentFormula(VelocityFormula formula) {
    final state = this.state;

    // 获取默认变量并确保没有空值
    final newVariables = CalculationService.getDefaultFormulaVariables(formula);
    final cleanedVariables = <String, double>{};
    newVariables.forEach((key, value) {
      cleanedVariables[key] = value;
    });

    if (state is FlowMeasurementLoaded) {
      emit(state.copyWith(
        currentFormula: formula,
        formulaVariables: cleanedVariables,
      ));
    } else if (state is FlowMeasurementCalculated) {
      emit(FlowMeasurementLoaded(
        verticalLines: state.result.verticalLines,
        waterLevel: state.result.waterLevel,
        currentFormula: formula,
        formulaVariables: cleanedVariables,
        lastCalculation: state.result,
      ));
    }
  }

  // 更新公式变量 - 确保没有空值
  void updateFormulaVariables(Map<String, double> variables) {
    // 清理变量，确保没有null值 - 增强安全性
    final cleanedVariables = <String, double>{};
    variables.forEach((key, value) {
      if (value != null) {
        cleanedVariables[key] = value;
      } else {
        print('警告: 传入的变量 $key 为 null，使用默认值 0.0');
        cleanedVariables[key] = 0.0;
      }
    });

    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      emit(state.copyWith(formulaVariables: cleanedVariables));
    } else if (state is FlowMeasurementCalculated) {
      emit(FlowMeasurementLoaded(
        verticalLines: state.result.verticalLines,
        waterLevel: state.result.waterLevel,
        currentFormula: state.currentFormula,
        formulaVariables: cleanedVariables,
        lastCalculation: state.result,
      ));
    }
  }

  // 设置水位
  void setWaterLevel(double waterLevel) {
    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      emit(state.copyWith(waterLevel: waterLevel));
    } else if (state is FlowMeasurementCalculated) {
      emit(FlowMeasurementLoaded(
        verticalLines: state.result.verticalLines,
        waterLevel: waterLevel,
        currentFormula: state.currentFormula,
        formulaVariables: state.formulaVariables,
        lastCalculation: state.result,
      ));
    }
  }

  // 添加垂线
  void addVerticalLine(VerticalLine line) {
    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      final newLines = List<VerticalLine>.from(state.verticalLines)..add(line);
      emit(state.copyWith(verticalLines: newLines));
    } else if (state is FlowMeasurementCalculated) {
      final newLines = List<VerticalLine>.from(state.result.verticalLines)..add(line);
      emit(FlowMeasurementLoaded(
        verticalLines: newLines,
        waterLevel: state.result.waterLevel,
        currentFormula: state.currentFormula,
        formulaVariables: state.formulaVariables,
        lastCalculation: state.result,
      ));
    }
  }

  // 更新垂线
  void updateVerticalLine(int index, VerticalLine line) {
    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      final newLines = List<VerticalLine>.from(state.verticalLines);
      if (index >= 0 && index < newLines.length) {
        newLines[index] = line;
        emit(state.copyWith(verticalLines: newLines));
      }
    } else if (state is FlowMeasurementCalculated) {
      final newLines = List<VerticalLine>.from(state.result.verticalLines);
      if (index >= 0 && index < newLines.length) {
        newLines[index] = line;
        emit(FlowMeasurementLoaded(
          verticalLines: newLines,
          waterLevel: state.result.waterLevel,
          currentFormula: state.currentFormula,
          formulaVariables: state.formulaVariables,
          lastCalculation: state.result,
        ));
      }
    }
  }

  // 删除垂线
  void removeVerticalLine(int index) {
    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      final newLines = List<VerticalLine>.from(state.verticalLines);
      if (index >= 0 && index < newLines.length) {
        newLines.removeAt(index);
        emit(state.copyWith(verticalLines: newLines));
      }
    } else if (state is FlowMeasurementCalculated) {
      final newLines = List<VerticalLine>.from(state.result.verticalLines);
      if (index >= 0 && index < newLines.length) {
        newLines.removeAt(index);
        emit(FlowMeasurementLoaded(
          verticalLines: newLines,
          waterLevel: state.result.waterLevel,
          currentFormula: state.currentFormula,
          formulaVariables: state.formulaVariables,
          lastCalculation: state.result,
        ));
      }
    }
  }

  // 计算流量 - 完全修复版本
  void calculateFlow() {
    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      print('=== 开始计算流量 ===');
      print('垂线数量: ${state.verticalLines.length}');
      print('当前公式: ${state.currentFormula.formula}');
      print('公式变量: ${state.formulaVariables}');
      print('水位: ${state.waterLevel}');

      // 打印每条垂线的详细信息
      for (int i = 0; i < state.verticalLines.length; i++) {
        final line = state.verticalLines[i];
        print('垂线 $i: ${line.lineNumber}, 无水: ${line.isDry}, 水深: ${line.waterDepth}, ' +
            '流速数据: ${line.velocityData?.totalRevolutions ?? "无"}/${line.velocityData?.totalTime ?? "无"}');
      }

      if (state.verticalLines.length < 2) {
        emit(FlowMeasurementError('至少需要2条垂线数据才能计算流量'));
        return;
      }

      // 检查公式变量是否包含null值 - 彻底修复
      final safeVariables = <String, double>{};
      state.formulaVariables.forEach((key, value) {
        if (value == null) {
          print('严重警告: 公式变量 $key 为 null，使用默认值 0.0');
          safeVariables[key] = 0.0;
        } else {
          safeVariables[key] = value;
        }
      });

      // 确保关键变量存在
      if (!safeVariables.containsKey('a')) {
        print('警告: 缺少变量 a，使用默认值 0.2405');
        safeVariables['a'] = 0.2405;
      }
      if (!safeVariables.containsKey('b')) {
        print('警告: 缺少变量 b，使用默认值 0.0124');
        safeVariables['b'] = 0.0124;
      }

      // 检查是否有有效的测量点
      final validLines = state.verticalLines.where((line) => line.isValidMeasurement).toList();
      print('有效测量点数量: ${validLines.length}');

      if (validLines.isEmpty) {
        emit(FlowMeasurementError('没有有效的测量数据。请确保：\n1. 有水区域已测量流速\n2. 无水区域标记为无水\n3. 测量时间大于零'));
        return;
      }

      try {
        print('开始调用 CalculationService.calculateVelocityFlow...');
        print('使用安全变量: $safeVariables');

        final result = CalculationService.calculateVelocityFlow(
          lines: state.verticalLines,
          waterLevel: state.waterLevel,
          formula: state.currentFormula,
          formulaVariables: safeVariables,
        );

        print('=== 流量计算完成 ===');
        print('总流量: ${result.totalFlow} m³/s');
        print('平均流速: ${result.averageVelocity} m/s');
        print('断面面积: ${result.crossSectionArea} m²');
        print('水面宽度: ${result.waterWidth} m');
        print('最大流速: ${result.maxVelocity} m/s');

        emit(FlowMeasurementCalculated(
          result: result,
          currentFormula: state.currentFormula,
          formulaVariables: safeVariables,
        ));
      } catch (e, stackTrace) {
        print('=== 计算失败 ===');
        print('异常: $e');
        print('堆栈跟踪: $stackTrace');

        // 提供更友好的错误信息
        String errorMessage = '计算失败: $e';
        if (e.toString().contains('Null') && e.toString().contains('String')) {
          errorMessage = '计算引擎错误: 公式解析失败。请检查公式变量配置。';
        } else if (e.toString().contains('除以零')) {
          errorMessage = '计算错误: 测量时间不能为零。';
        } else if (e.toString().contains('垂线间距')) {
          errorMessage = '数据错误: 垂线间距必须为正数。';
        }

        emit(FlowMeasurementError(errorMessage));
      }
    }
  }

  // 重置测量
  void resetMeasurement() {
    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      emit(state.copyWith(
        verticalLines: [],
        waterLevel: 0.0,
        lastCalculation: null,
      ));
    } else if (state is FlowMeasurementCalculated) {
      emit(FlowMeasurementLoaded(
        verticalLines: [],
        waterLevel: 0.0,
        currentFormula: state.currentFormula,
        formulaVariables: state.formulaVariables,
        lastCalculation: null,
      ));
    }
  }

  // 清除错误
  void clearError() {
    final state = this.state;
    if (state is FlowMeasurementError) {
      _initialize();
    }
  }

  // 添加无水垂线
  void addDryVerticalLine(String lineNumber, double startDistance, double waterDepth) {
    final dryLine = VerticalLine.dryPoint(
      lineNumber: lineNumber,
      startDistance: startDistance,
      waterDepth: waterDepth,
    );
    addVerticalLine(dryLine);
  }

  // 批量设置无水区域
  void markAsDryArea(int startIndex, int endIndex) {
    final state = this.state;
    if (state is FlowMeasurementLoaded) {
      final newLines = List<VerticalLine>.from(state.verticalLines);
      for (int i = startIndex; i <= endIndex && i < newLines.length; i++) {
        newLines[i] = newLines[i].copyWith(isDry: true, velocityData: null);
      }
      emit(state.copyWith(verticalLines: newLines));
    } else if (state is FlowMeasurementCalculated) {
      final newLines = List<VerticalLine>.from(state.result.verticalLines);
      for (int i = startIndex; i <= endIndex && i < newLines.length; i++) {
        newLines[i] = newLines[i].copyWith(isDry: true, velocityData: null);
      }
      emit(FlowMeasurementLoaded(
        verticalLines: newLines,
        waterLevel: state.result.waterLevel,
        currentFormula: state.currentFormula,
        formulaVariables: state.formulaVariables,
        lastCalculation: state.result,
      ));
    }
  }

  // 测试公式计算 - 修复版本
  void testFormulaCalculation(int testRevolutions, double testTime) {
    final state = this.state;

    // 只在有公式和变量的状态下进行测试
    if (state is FlowMeasurementLoaded) {
      _performTestCalculation(
        state.currentFormula,
        state.formulaVariables,
        testRevolutions,
        testTime,
      );
    } else if (state is FlowMeasurementCalculated) {
      _performTestCalculation(
        state.currentFormula,
        state.formulaVariables,
        testRevolutions,
        testTime,
      );
    } else {
      print('测试失败: 当前状态不支持公式测试');
    }
  }

  // 执行测试计算的辅助方法
  void _performTestCalculation(
      VelocityFormula currentFormula,
      Map<String, double> formulaVariables,
      int testRevolutions,
      double testTime,
      ) {
    try {
      // 确保变量安全
      final safeVariables = <String, double>{};
      formulaVariables.forEach((key, value) {
        safeVariables[key] = value ?? 0.0;
      });

      final result = CalculationService.testFormulaCalculation(
        formula: currentFormula,
        variables: safeVariables,
        testRevolutions: testRevolutions,
        testTime: testTime,
      );

      print('公式测试结果: $result m/s (N=$testRevolutions, T=$testTime)');
    } catch (e) {
      print('公式测试失败: $e');
    }
  }
}