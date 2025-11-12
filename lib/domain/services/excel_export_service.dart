import 'dart:io';
import 'package:excel/excel.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import '../entities/vertical_line.dart';
import '../entities/river_calculation.dart';
import '../entities/flow_measurement.dart';
import 'calculation_service.dart';

// 添加缺失的 VelocityFlowResult 类
class VelocityFlowResult {
  final double totalFlow;
  final double averageVelocity;
  final double crossSectionArea;
  final double waterSurfaceWidth;
  final double maxVelocity;
  final double averageDepth;
  final double maxDepth;
  final List<double> sectionFlows;
  final List<double> sectionAreas;
  final List<double> pointVelocities;
  final List<double> sectionAverageVelocities;
  final List<double> sectionAverageDepths;
  final List<double> sectionWidths;
  final List<double> depths;
  final List<double> distances;

  const VelocityFlowResult({
    required this.totalFlow,
    required this.averageVelocity,
    required this.crossSectionArea,
    required this.waterSurfaceWidth,
    required this.maxVelocity,
    required this.averageDepth,
    required this.maxDepth,
    required this.sectionFlows,
    required this.sectionAreas,
    required this.pointVelocities,
    required this.sectionAverageVelocities,
    required this.sectionAverageDepths,
    required this.sectionWidths,
    required this.depths,
    required this.distances,
  });
}

class ExcelExportService {
  // 导出流速仪法测算数据到Excel（修复版）- 按照您提供的表格格式
  static Future<String> exportVelocityFlowCalculation({
    required String channelName, // 渠道名称（可自定义）
    required List<VerticalLine> verticalLines,
    required Map<String, double> formulaVariables,
    required double waterLevel,
    required VelocityFlowResult calculationResult,
    required String measurer, // 施测人
    required String calculator, // 计算人
    String instrumentFormula = "v=0.2405（N/T)+0.0124",
    String instrumentNumber = "LS-001", // 流速仪牌号
  }) async {
    try {
      // 检查存储权限
      if (!await _requestStoragePermission()) {
        throw Exception('没有存储权限');
      }

      // 创建Excel工作簿
      var excel = Excel.createExcel();
      var sheet = excel['Sheet0'];

      // 获取当前系统时间
      final now = DateTime.now();
      final startTime = now;
      final endTime = now.add(Duration(minutes: 30));

      // 设置表格标题
      _setCellValue(sheet, 'A1', '${channelName}渠道或引水口测探、测速记载及流量计算表 (畅流期流速仪法)表一');
      sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('P1'));

      // 设置施测时间（自动获取系统时间）
      final measurementTime = '${now.year}年${now.month}月${now.day}日${now.hour}时${now.minute}分至${endTime.day}日${endTime.hour}时${endTime.minute}分';
      _setCellValue(sheet, 'A2', '施测时间：$measurementTime(平均：${now.hour}时${now.minute + 15}分)');
      sheet.merge(CellIndex.indexByString('A2'), CellIndex.indexByString('P2'));

      // 设置流速仪信息
      final instrumentInfo = '流速仪牌号及公式：$instrumentFormula 使用次数： 停表牌号：';
      _setCellValue(sheet, 'A3', instrumentInfo);
      sheet.merge(CellIndex.indexByString('A3'), CellIndex.indexByString('P3'));

      // 设置表头
      _setupTableHeaders(sheet);

      // 填充数据行
      _fillDataRows(sheet, verticalLines, calculationResult, waterLevel);

      // 填充汇总数据
      _fillSummaryData(sheet, calculationResult, waterLevel, measurer, calculator);

      // 保存文件
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/${channelName}渠道流量计算表_$timestamp.xlsx';

      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      return filePath;
    } catch (e) {
      throw Exception('导出Excel失败: $e');
    }
  }

  // 添加缺失的水位流量数据导出方法
  static Future<bool> exportWaterLevelFlowData({
    required String stationName,
    required List<RiverCalculation> riverCalculations,
    required Map<String, dynamic> userProvidedData,
    required String fileName,
  }) async {
    try {
      // 检查存储权限
      if (!await _requestStoragePermission()) {
        throw Exception('没有存储权限');
      }

      // 创建Excel工作簿
      var excel = Excel.createExcel();
      var sheet = excel['Sheet1'];

      // 设置表头
      _setCellValue(sheet, 'A1', '$stationName - 水位流量计算表');
      sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('E1'));

      // 表头
      _setCellValue(sheet, 'A2', '序号');
      _setCellValue(sheet, 'B2', '河道名称');
      _setCellValue(sheet, 'C2', '水位(m)');
      _setCellValue(sheet, 'D2', '流量(m³/s)');
      _setCellValue(sheet, 'E2', '计算时间');

      // 填充数据
      for (int i = 0; i < riverCalculations.length; i++) {
        final calculation = riverCalculations[i];
        final row = i + 3;

        _setCellValue(sheet, 'A$row', '${i + 1}');
        _setCellValue(sheet, 'B$row', calculation.parameterTable.riverName);
        _setCellValue(sheet, 'C$row', calculation.waterLevel.toStringAsFixed(2));
        _setCellValue(sheet, 'D$row', calculation.flowRate.toStringAsFixed(3));
        _setCellValue(sheet, 'E$row', DateTime.now().toString());
      }

      // 汇总行
      final totalRow = riverCalculations.length + 3;
      _setCellValue(sheet, 'A$totalRow', '总计');
      _setCellValue(sheet, 'D$totalRow', riverCalculations
          .fold(0.0, (sum, calc) => sum + calc.flowRate)
          .toStringAsFixed(3));

      // 保存文件
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      return true;
    } catch (e) {
      print('导出水位流量数据失败: $e');
      return false;
    }
  }

  // 添加缺失的流速测量数据导出方法
  static Future<bool> exportFlowMeasurementData({
    required String stationName,
    required FlowMeasurement flowMeasurement,
    required Map<String, dynamic> userProvidedData,
    required List<Map<String, dynamic>> calculatedData,
    required String fileName,
  }) async {
    try {
      // 检查存储权限
      if (!await _requestStoragePermission()) {
        throw Exception('没有存储权限');
      }

      // 创建Excel工作簿
      var excel = Excel.createExcel();
      var sheet = excel['Sheet1'];

      // 设置表头
      _setCellValue(sheet, 'A1', '$stationName - 流速测量数据表');
      sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('H1'));

      // 表头
      _setCellValue(sheet, 'A2', '垂线编号');
      _setCellValue(sheet, 'B2', '起点距(m)');
      _setCellValue(sheet, 'C2', '水深(m)');
      _setCellValue(sheet, 'D2', '转数');
      _setCellValue(sheet, 'E2', '测速时长(s)');
      _setCellValue(sheet, 'F2', '点流速(m/s)');
      _setCellValue(sheet, 'G2', '部分流速(m/s)');
      _setCellValue(sheet, 'H2', '是否有效');

      // 填充数据
      for (int i = 0; i < calculatedData.length; i++) {
        final data = calculatedData[i];
        final row = i + 3;

        _setCellValue(sheet, 'A$row', data['lineNumber']?.toString() ?? '');
        _setCellValue(sheet, 'B$row', data['distance']?.toString() ?? '0.00');
        _setCellValue(sheet, 'C$row', data['depth']?.toString() ?? '0.00');
        _setCellValue(sheet, 'D$row', data['revolutionCount']?.toString() ?? '0');
        _setCellValue(sheet, 'E$row', data['duration']?.toString() ?? '0');
        _setCellValue(sheet, 'F$row', data['pointVelocity']?.toString() ?? '0.000');
        _setCellValue(sheet, 'G$row', data['sectionVelocity']?.toString() ?? '0.000');
        _setCellValue(sheet, 'H$row', (data['isValid'] == true) ? '是' : '否');
      }

      // 汇总信息
      final summaryRow = calculatedData.length + 4;
      _setCellValue(sheet, 'A$summaryRow', '测量汇总:');
      _setCellValue(sheet, 'B$summaryRow', '总流量: ${flowMeasurement.totalFlow.toStringAsFixed(3)} m³/s');
      _setCellValue(sheet, 'C$summaryRow', '平均流速: ${flowMeasurement.averageVelocity.toStringAsFixed(2)} m/s');
      _setCellValue(sheet, 'D$summaryRow', '断面面积: ${flowMeasurement.crossSectionArea.toStringAsFixed(2)} m²');

      // 保存文件
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      return true;
    } catch (e) {
      print('导出流速测量数据失败: $e');
      return false;
    }
  }

  // 设置表格头部
  static void _setupTableHeaders(Sheet sheet) {
    // 第一行表头（合并单元格）
    List<String> mainHeaders = [
      '垂线号数', '', '起点距', '测得水深', '流速仪位置', '', '测速记录', '', '流速 (m/s)', '', '',
      '测深垂线间(m)', '', '水道断面面(m²)', '', '部分流量\n(m³/s)'
    ];

    // 第二行表头
    List<String> subHeaders = [
      '测深', '测速', '(m)', '(m)', '相对', '测点深\n(m)', '总转数', '总历时\n(s)', '测点', '垂线平均', '部分平均',
      '平均水深', '间距', '测深垂线间', '部分', ''
    ];

    // 设置第一行表头
    for (int i = 0; i < mainHeaders.length; i++) {
      sheet.merge(CellIndex.indexByString('${_getColumnName(i)}4'), CellIndex.indexByString('${_getColumnName(i)}4'));
      _setCellValue(sheet, '${_getColumnName(i)}4', mainHeaders[i]);
    }

    // 设置第二行表头
    for (int i = 0; i < subHeaders.length; i++) {
      _setCellValue(sheet, '${_getColumnName(i)}5', subHeaders[i]);
    }
  }

  // 填充数据行
  static void _fillDataRows(Sheet sheet, List<VerticalLine> verticalLines, VelocityFlowResult result, double waterLevel) {
    int row = 6; // 从第6行开始填充数据

    // 过滤有效垂线（排除水深为0的岸边）
    List<VerticalLine> validLines = verticalLines.where((line) => line.depth > 0).toList();

    // 填充左岸数据（第1行）
    _setCellValue(sheet, 'A$row', '左岸');
    _setCellValue(sheet, 'B$row', '0'); // 测速标记为0
    _setCellValue(sheet, 'C$row', '0.00'); // 起点距
    _setCellValue(sheet, 'D$row', '0.00'); // 水深
    _setCellValue(sheet, 'K$row', result.sectionAverageVelocities.isNotEmpty ? result.sectionAverageVelocities[0].toStringAsFixed(3) : '0.000');
    _setCellValue(sheet, 'L$row', result.sectionAverageDepths.isNotEmpty ? result.sectionAverageDepths[0].toStringAsFixed(2) : '0.00');
    _setCellValue(sheet, 'M$row', result.sectionWidths.isNotEmpty ? result.sectionWidths[0].toStringAsFixed(2) : '0.00');
    _setCellValue(sheet, 'O$row', result.sectionAreas.isNotEmpty ? result.sectionAreas[0].toStringAsFixed(2) : '0.00');
    _setCellValue(sheet, 'P$row', result.sectionFlows.isNotEmpty ? result.sectionFlows[0].toStringAsFixed(3) : '0.000');

    // 填充有效垂线数据
    for (int i = 0; i < validLines.length; i++) {
      row++;
      var line = validLines[i];

      _setCellValue(sheet, 'A$row', '${i + 1}');
      _setCellValue(sheet, 'B$row', '1'); // 测速标记为1
      _setCellValue(sheet, 'C$row', line.distance.toStringAsFixed(2));
      _setCellValue(sheet, 'D$row', line.depth.toStringAsFixed(2));

      // 流速仪位置（相对水深0.6）
      _setCellValue(sheet, 'E$row', '0.6');
      _setCellValue(sheet, 'F$row', (line.depth * 0.6).toStringAsFixed(2));

      // 测速记录
      if (line.revolutionCount != null && line.duration != null) {
        _setCellValue(sheet, 'G$row', line.revolutionCount.toString());
        _setCellValue(sheet, 'H$row', line.duration!.toStringAsFixed(0));
      }

      // 测点流速
      if (i < result.pointVelocities.length) {
        _setCellValue(sheet, 'I$row', result.pointVelocities[i].toStringAsFixed(3));
      }

      // 部分平均流速
      if (i < result.sectionAverageVelocities.length) {
        _setCellValue(sheet, 'K$row', result.sectionAverageVelocities[i].toStringAsFixed(3));
      }

      // 平均水深
      if (i < result.sectionAverageDepths.length) {
        _setCellValue(sheet, 'L$row', result.sectionAverageDepths[i].toStringAsFixed(2));
      }

      // 间距
      if (i < result.sectionWidths.length) {
        _setCellValue(sheet, 'M$row', result.sectionWidths[i].toStringAsFixed(2));
      }

      // 部分面积
      if (i < result.sectionAreas.length) {
        _setCellValue(sheet, 'O$row', result.sectionAreas[i].toStringAsFixed(2));
      }

      // 部分流量
      if (i < result.sectionFlows.length) {
        _setCellValue(sheet, 'P$row', result.sectionFlows[i].toStringAsFixed(3));
      }
    }

    // 填充右岸数据（最后一行）
    row++;
    _setCellValue(sheet, 'A$row', '右岸');
    _setCellValue(sheet, 'B$row', '0'); // 测速标记为0
    _setCellValue(sheet, 'C$row', validLines.isNotEmpty ? (validLines.last.distance + 1.0).toStringAsFixed(2) : '0.00');
    _setCellValue(sheet, 'D$row', '0.00'); // 水深
  }

  // 填充汇总数据
  static void _fillSummaryData(Sheet sheet, VelocityFlowResult result, double waterLevel, String measurer, String calculator) {
    int startRow = 15;

    // 断面流量
    _setCellValue(sheet, 'A$startRow', '断面流量');
    _setCellValue(sheet, 'C$startRow', '${result.totalFlow.toStringAsFixed(3)}(m³/s)');

    _setCellValue(sheet, 'D$startRow', '水面宽');
    _setCellValue(sheet, 'F$startRow', '${result.waterSurfaceWidth.toStringAsFixed(2)}(m)');

    _setCellValue(sheet, 'H$startRow', '水尺编号');
    _setCellValue(sheet, 'J$startRow', '水尺读数 (m)');
    _setCellValue(sheet, 'N$startRow', '水尺零点高程(m)');
    _setCellValue(sheet, 'P$startRow', '水位(m)');

    startRow++;
    // 水道断面面积
    _setCellValue(sheet, 'A$startRow', '水道断面面积');
    _setCellValue(sheet, 'C$startRow', '${result.crossSectionArea.toStringAsFixed(2)}(m²)');

    _setCellValue(sheet, 'D$startRow', '平均水深');
    _setCellValue(sheet, 'F$startRow', '${result.averageDepth.toStringAsFixed(2)}(m)');

    _setCellValue(sheet, 'J$startRow', '始：${waterLevel.toStringAsFixed(2)}终：${waterLevel.toStringAsFixed(2)}平均：${waterLevel.toStringAsFixed(2)}');

    startRow++;
    // 平均流速
    _setCellValue(sheet, 'A$startRow', '平均流速');
    _setCellValue(sheet, 'C$startRow', '${result.averageVelocity.toStringAsFixed(2)}(m/s)');

    _setCellValue(sheet, 'D$startRow', '最大水深');
    _setCellValue(sheet, 'F$startRow', '${result.maxDepth.toStringAsFixed(2)}(m)');

    startRow++;
    // 最大测点流速
    _setCellValue(sheet, 'A$startRow', '最大测点流速');
    _setCellValue(sheet, 'C$startRow', '${result.maxVelocity.toStringAsFixed(2)}(m/s)');

    _setCellValue(sheet, 'D$startRow', '相应水位');
    _setCellValue(sheet, 'F$startRow', '${waterLevel.toStringAsFixed(2)}(m)');

    // 操作人员信息
    startRow++;
    _setCellValue(sheet, 'A$startRow', '施测：$measurer计算：$calculator核校：复校：施测号数');
  }

  // 设置单元格值
  static void _setCellValue(Sheet sheet, String cellAddress, String value) {
    try {
      sheet.cell(CellIndex.indexByString(cellAddress)).value = value;
    } catch (e) {
      print('设置单元格 $cellAddress 失败: $e');
    }
  }

  // 获取列名
  static String _getColumnName(int index) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    if (index < letters.length) {
      return letters[index];
    }
    return 'A';
  }

  // 请求存储权限
  static Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
      }
      return status.isGranted;
    }
    return true;
  }

  // 打开Excel文件
  static Future<void> openExcelFile(String filePath) async {
    // 这里可以使用 open_file 包打开文件
    // await OpenFile.open(filePath);
    print('Excel文件已保存到: $filePath');
  }
}