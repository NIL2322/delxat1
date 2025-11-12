import '../domain/entities/vertical_line.dart';

class ValidationUtils {
  // 验证垂线数据是否有效
  static String? validateVerticalLine(VerticalLine line) {
    if (line.isDry) {
      return null; // 无水区域总是有效的
    }

    if (line.waterDepth < 0) {
      return '水深不能为负数';
    }

    // 有水区域必须测量流速
    if (line.waterDepth > 0 && line.velocityData == null) {
      return '有水区域必须测量流速';
    }

    // 验证流速数据
    if (line.velocityData != null) {
      if (line.velocityData!.totalTime <= 0) {
        return '测量时间必须大于零';
      }
      if (line.velocityData!.totalRevolutions < 0) {
        return '转数不能为负数';
      }
    }

    return null;
  }

  // 验证流速公式参数
  static void validateFlowParameters(double N, double T) {
    if (T <= 0) {
      throw Exception('测量时间T必须大于零，当前值: $T');
    }
    if (N < 0) {
      throw Exception('转数N不能为负数，当前值: $N');
    }
    if (!T.isFinite) {
      throw Exception('测量时间T必须是有效数值');
    }
    if (!N.isFinite) {
      throw Exception('转数N必须是有效数值');
    }
  }

  // 检查断面数据是否完整
  static bool isSectionDataComplete(List<VerticalLine> lines) {
    if (lines.length < 2) return false;

    // 检查是否有至少2个有效测量点（非无水区域且有水深）
    final validMeasurements = lines.where((line) =>
    !line.isDry && line.waterDepth > 0 && line.velocityData != null
    ).length;

    return validMeasurements >= 2;
  }

  // 获取有效测量点数量
  static int getValidMeasurementCount(List<VerticalLine> lines) {
    return lines.where((line) =>
    !line.isDry && line.waterDepth > 0 && line.velocityData != null
    ).length;
  }

  // 安全类型转换方法
  static double safeParseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  // 安全转换整数
  static int safeParseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }
}