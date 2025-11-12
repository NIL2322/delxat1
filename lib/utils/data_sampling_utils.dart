class DataSamplingUtils {
  /// 对大数据集进行抽样，确保性能
  static List<T> sampleData<T>(
      List<T> data, {
        required int maxPoints,
        required double Function(T) valueExtractor,
      }) {
    if (data.length <= maxPoints) {
      return data;
    }

    // 使用等间隔抽样
    final sampled = <T>[];
    final step = data.length / maxPoints;

    for (int i = 0; i < maxPoints; i++) {
      final index = (i * step).floor();
      if (index < data.length) {
        sampled.add(data[index]);
      }
    }

    // 确保包含首尾数据点
    if (sampled.isNotEmpty) {
      if (sampled.first != data.first) {
        sampled.insert(0, data.first);
      }
      if (sampled.last != data.last) {
        sampled.add(data.last);
      }
    }

    return sampled;
  }

  /// 对时间序列数据进行智能抽样
  static List<TimeSeriesPoint> sampleTimeSeries(
      List<TimeSeriesPoint> data, {
        int maxPoints = 50,
      }) {
    if (data.length <= maxPoints) {
      return data;
    }

    // 按时间排序
    data.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // 使用基于时间变化的智能抽样
    final sampled = <TimeSeriesPoint>[];
    final totalDuration = data.last.timestamp.difference(data.first.timestamp);
    final targetInterval = totalDuration ~/ maxPoints;

    DateTime lastSampledTime = data.first.timestamp;
    sampled.add(data.first);

    for (int i = 1; i < data.length - 1; i++) {
      final current = data[i];
      final timeDiff = current.timestamp.difference(lastSampledTime);

      // 如果时间间隔足够大，或者数值变化显著，则采样
      if (timeDiff >= targetInterval || _isSignificantChange(current.value, sampled.last.value)) {
        sampled.add(current);
        lastSampledTime = current.timestamp;
      }
    }

    // 确保包含最后一个点
    if (sampled.last != data.last) {
      sampled.add(data.last);
    }

    return sampled;
  }

  static bool _isSignificantChange(double current, double previous) {
    const threshold = 0.1; // 10% 变化阈值
    return (current - previous).abs() / previous.abs() > threshold;
  }
}

class TimeSeriesPoint {
  final DateTime timestamp;
  final double value;

  TimeSeriesPoint(this.timestamp, this.value);
}