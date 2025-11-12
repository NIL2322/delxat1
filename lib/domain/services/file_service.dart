import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:permission_handler/permission_handler.dart';

import '../entities/parameter_table.dart';
import '../entities/calculation_record.dart';

class FileService {
  static const String _exportDirectoryName = 'FlowCalculator';

  Future<FileOperationResult> exportParameterTables(List<ParameterTable> tables) async {
    try {
      // 检查权限
      final hasPermission = await _requestPermissions();
      if (!hasPermission) {
        return FileOperationResult.error('没有文件存储权限，无法导出数据');
      }

      if (tables.isEmpty) {
        return FileOperationResult.error('没有参数表数据可以导出');
      }

      // 准备CSV数据
      final List<List<dynamic>> csvData = [];

      // 添加表头
      csvData.add([
        '河道编号',
        '河道名称',
        '生效日期',
        '水位(m)',
        '流量(m³/s)',
      ]);

      // 添加数据行
      int totalPoints = 0;
      for (final table in tables) {
        for (final point in table.points) {
          csvData.add([
            table.riverCode,
            table.riverName,
            _formatDateForCsv(table.effectiveDate),
            point.waterLevel,
            point.flowRate,
          ]);
          totalPoints++;
        }
      }

      // 生成文件名
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'parameter_tables_$timestamp.csv';

      // 写入文件
      final file = await _getExportFile(fileName);
      final csvString = const ListToCsvConverter().convert(csvData);
      await file.writeAsString(csvString, flush: true);

      return FileOperationResult.success(
        filePath: file.path,
        message: '成功导出 ${tables.length} 个参数表，共 $totalPoints 个参数点',
      );
    } catch (e) {
      return FileOperationResult.error('导出参数表失败: $e');
    }
  }

  Future<FileOperationResult> exportCalculationRecords(List<CalculationRecord> records) async {
    try {
      // 检查权限
      final hasPermission = await _requestPermissions();
      if (!hasPermission) {
        return FileOperationResult.error('没有文件存储权限，无法导出数据');
      }

      if (records.isEmpty) {
        return FileOperationResult.error('没有计算记录数据可以导出');
      }

      // 准备CSV数据
      final List<List<dynamic>> csvData = [];

      // 添加表头
      csvData.add([
        '河道编号',
        '河道名称',
        '水位(m)',
        '流量(m³/s)',
        '时间戳',
        '备注'
      ]);

      // 添加数据行
      for (final record in records) {
        csvData.add([
          record.riverCode,
          record.riverName,
          record.waterLevel,
          record.flowRate,
          record.timestamp.toIso8601String(),
          record.notes ?? '',
        ]);
      }

      // 生成文件名
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'calculation_records_$timestamp.csv';

      // 写入文件
      final file = await _getExportFile(fileName);
      final csvString = const ListToCsvConverter().convert(csvData);
      await file.writeAsString(csvString, flush: true);

      return FileOperationResult.success(
        filePath: file.path,
        message: '成功导出 ${records.length} 条计算记录',
      );
    } catch (e) {
      return FileOperationResult.error('导出计算记录失败: $e');
    }
  }

  Future<ImportResult> importParameterTables() async {
    try {
      // 检查权限
      final hasPermission = await _requestPermissions();
      if (!hasPermission) {
        return ImportResult(
          successCount: 0,
          totalCount: 0,
          errors: ['没有文件读取权限，无法导入数据'],
        );
      }

      // 选择文件
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return ImportResult(
          successCount: 0,
          totalCount: 0,
          errors: ['用户取消了文件选择'],
        );
      }

      final file = File(result.files.single.path!);
      final csvString = await file.readAsString();
      final List<List<dynamic>> csvData = const CsvToListConverter().convert(csvString);

      if (csvData.isEmpty || csvData.length < 2) {
        return ImportResult(
          successCount: 0,
          totalCount: 0,
          errors: ['CSV文件为空或格式不正确'],
        );
      }

      // 跳过表头
      final dataRows = csvData.skip(1).toList();
      final tables = <ParameterTable>[];
      final tableMap = <String, ParameterTable>{};
      final errors = <String>[];

      for (int i = 0; i < dataRows.length; i++) {
        final row = dataRows[i];
        try {
          if (row.length >= 5) {
            final riverCode = row[0].toString();
            final riverName = row[1].toString();
            final effectiveDate = DateTime.parse(row[2].toString());
            final waterLevel = double.parse(row[3].toString());
            final flowRate = double.parse(row[4].toString());

            final key = '$riverCode|${effectiveDate.millisecondsSinceEpoch}';

            if (!tableMap.containsKey(key)) {
              tableMap[key] = ParameterTable(
                riverCode: riverCode,
                riverName: riverName,
                effectiveDate: effectiveDate,
                points: [],
              );
            }

            tableMap[key]!.points.add(ParameterPoint(
              waterLevel: waterLevel,
              flowRate: flowRate,
            ));
          } else {
            errors.add('第${i + 2}行数据格式不正确');
          }
        } catch (e) {
          errors.add('第${i + 2}行数据解析失败: $e');
        }
      }

      tables.addAll(tableMap.values);

      return ImportResult(
        successCount: tables.length,
        totalCount: dataRows.length,
        errors: errors,
        data: tables,
      );
    } catch (e) {
      return ImportResult(
        successCount: 0,
        totalCount: 0,
        errors: ['导入失败: $e'],
      );
    }
  }

  Future<void> openExportedFile(String filePath) async {
    try {
      await OpenFile.open(filePath);
    } catch (e) {
      throw Exception('打开文件失败: $e');
    }
  }

  // 私有方法
  Future<bool> _requestPermissions() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.status;
      if (!status.isGranted) {
        final result = await Permission.storage.request();
        return result.isGranted;
      }
      return true;
    }
    return true;
  }

  Future<String?> getExportDirectory() async {
    if (Platform.isAndroid) {
      final directory = await getExternalStorageDirectory();
      return directory?.path;
    } else if (Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    }
    return null;
  }

  Future<File> _getExportFile(String fileName) async {
    final directory = await getExportDirectory();
    if (directory != null) {
      final exportDir = Directory('$directory/$_exportDirectoryName');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      return File('${exportDir.path}/$fileName');
    }
    throw Exception('无法访问存储目录');
  }

  String _formatDateForCsv(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class FileOperationResult {
  final bool success;
  final String? filePath;
  final String message;

  const FileOperationResult({
    required this.success,
    this.filePath,
    required this.message,
  });

  factory FileOperationResult.success({
    String? filePath,
    required String message,
  }) {
    return FileOperationResult(
      success: true,
      filePath: filePath,
      message: message,
    );
  }

  factory FileOperationResult.error(String message) {
    return FileOperationResult(
      success: false,
      message: message,
    );
  }
}

class ImportResult {
  final int successCount;
  final int totalCount;
  final List<String> errors;
  final List<ParameterTable>? data;

  const ImportResult({
    required this.successCount,
    required this.totalCount,
    required this.errors,
    this.data,
  });

  bool get hasErrors => errors.isNotEmpty;
}