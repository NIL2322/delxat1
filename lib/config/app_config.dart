class AppConfig {
  static const String appName = '流量计算器';
  static const String version = '1.0.0';
  static const String defaultAdminPassword = '123456';

  // 数据库配置
  static const String databaseName = 'flow_calculator.db';
  static const int databaseVersion = 2;

  // 图表配置
  static const int maxChartPoints = 30;
  static const int historyPageSize = 50;

  // 导出配置
  static const List<String> supportedExportFormats = ['csv'];
  static const String exportDirectory = 'FlowCalculator';

  // 计算配置
  static const int decimalPlaces = 2;
  static const double interpolationThreshold = 0.001;

  static bool get isDebug {
    bool inDebug = false;
    assert(() {
      inDebug = true;
      return true;
    }());
    return inDebug;
  }
}