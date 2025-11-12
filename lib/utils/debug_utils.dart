import '../domain/entities/velocity_formula.dart';
import '../domain/entities/vertical_line.dart';
import '../domain/services/calculation_service.dart';

class DebugUtils {
  // 检查公式变量的完整性
  static String checkFormulaVariables(VelocityFormula formula, Map<String, double> variables) {
    final issues = <String>[];

    // 检查必要的变量
    for (final variable in formula.variables) {
      if (!variables.containsKey(variable.symbol)) {
        issues.add('缺少变量: ${variable.symbol}');
      } else if (variables[variable.symbol] == null) {
        issues.add('变量 ${variable.symbol} 的值为 null');
      }
    }

    // 检查 N 和 T 是否存在
    if (!variables.containsKey('N')) {
      issues.add('缺少必要变量: N');
    }
    if (!variables.containsKey('T')) {
      issues.add('缺少必要变量: T');
    }

    if (issues.isEmpty) {
      return '公式变量检查通过';
    } else {
      return '公式变量问题: ${issues.join(', ')}';
    }
  }

  // 验证垂线数据
  static String validateLineData(VerticalLine line) {
    final issues = <String>[];

    if (line.lineNumber.isEmpty) {
      issues.add('垂线编号为空');
    }

    if (line.startDistance.isNaN || line.startDistance.isInfinite) {
      issues.add('起点距无效');
    }

    if (line.waterDepth.isNaN || line.waterDepth.isInfinite) {
      issues.add('水深无效');
    }

    if (!line.isDry && line.velocityData != null) {
      if (line.velocityData!.totalRevolutions < 0) {
        issues.add('转数为负数');
      }
      if (line.velocityData!.totalTime <= 0) {
        issues.add('测量时间无效');
      }
    }

    if (issues.isEmpty) {
      return '垂线数据有效';
    } else {
      return '垂线数据问题: ${issues.join(', ')}';
    }
  }

  // 测试公式计算
  static String testFormulaCalculation(VelocityFormula formula, Map<String, double> variables) {
    try {
      final result = CalculationService.testFormulaCalculation(
        formula: formula,
        variables: variables,
        testRevolutions: 10,
        testTime: 10,
      );
      return '公式测试通过，结果: $result m/s';
    } catch (e) {
      return '公式测试失败: $e';
    }
  }
}