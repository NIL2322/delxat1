import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../domain/entities/parameter_table.dart';
import '../../domain/entities/calculation_record.dart';

class DatabaseHelper {
  static const _databaseName = "FlowCalculator.db";
  static const _databaseVersion = 2;

  static const parameterTable = 'parameter_tables';
  static const parameterPointsTable = 'parameter_points';
  static const calculationRecordsTable = 'calculation_records';

  static Database? _database;
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $parameterTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        river_name TEXT NOT NULL,
        river_code TEXT NOT NULL,
        effective_date INTEGER NOT NULL,
        description TEXT,
        UNIQUE(river_code, effective_date)
      )
    ''');

    await db.execute('''
      CREATE TABLE $parameterPointsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        parameter_table_id INTEGER NOT NULL,
        water_level REAL NOT NULL,
        flow_rate REAL NOT NULL,
        FOREIGN KEY (parameter_table_id) REFERENCES $parameterTable (id) ON DELETE CASCADE,
        UNIQUE(parameter_table_id, water_level)
      )
    ''');

    await db.execute('''
      CREATE TABLE $calculationRecordsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        river_name TEXT NOT NULL,
        river_code TEXT NOT NULL,
        water_level REAL NOT NULL,
        flow_rate REAL NOT NULL,
        timestamp INTEGER NOT NULL,
        notes TEXT
      )
    ''');

    // 创建索引优化查询性能
    await db.execute('''
      CREATE INDEX idx_parameter_table_river_code ON $parameterTable (river_code)
    ''');

    await db.execute('''
      CREATE INDEX idx_parameter_points_table_id ON $parameterPointsTable (parameter_table_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_calculation_records_timestamp ON $calculationRecordsTable (timestamp)
    ''');

    await db.execute('''
      CREATE INDEX idx_calculation_records_river_code ON $calculationRecordsTable (river_code)
    ''');

    // 插入一些初始模拟数据
    await _insertMockData(db);
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // 从版本1升级到版本2：添加新字段
      await db.execute('''
        ALTER TABLE $calculationRecordsTable ADD COLUMN notes TEXT
      ''');

      await db.execute('''
        ALTER TABLE $parameterTable ADD COLUMN description TEXT
      ''');

      // 在升级时也插入模拟数据
      await _insertMockData(db);
    }
  }

  // 插入模拟数据 - 大幅减少数据量
  Future<void> _insertMockData(Database db) async {
    try {
      // 检查是否已有数据
      final count = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM $parameterTable'
      )) ?? 0;

      if (count == 0) {
        print('开始插入模拟数据...');

        // 使用批量插入提高性能
        await db.transaction((txn) async {
          // 只插入1条河流的少量数据用于测试
          final rivers = [
            {'name': '长江', 'code': 'CJ001', 'description': '长江主河道参数表'},
          ];

          for (final river in rivers) {
            final tableId = await txn.insert(parameterTable, {
              'river_name': river['name'],
              'river_code': river['code'],
              'effective_date': DateTime.now().millisecondsSinceEpoch,
              'description': river['description'],
            });

            // 批量插入参数点 - 只插入5个点
            final pointsBatch = <Map<String, dynamic>>[];
            for (int i = 0; i < 5; i++) {
              pointsBatch.add({
                'parameter_table_id': tableId,
                'water_level': 1.0 + i * 0.5,
                'flow_rate': 100.0 + i * 50.0,
              });
            }

            for (final point in pointsBatch) {
              await txn.insert(parameterPointsTable, point);
            }
          }

          // 批量插入计算记录 - 只插入5条记录
          final recordsBatch = <Map<String, dynamic>>[];
          final now = DateTime.now();
          for (int i = 0; i < 5; i++) {
            final date = DateTime(now.year, now.month, now.day - i);
            recordsBatch.add({
              'river_name': '长江',
              'river_code': 'CJ001',
              'water_level': 3.0 + (i % 3) * 0.5,
              'flow_rate': 300.0 + (i % 5) * 30.0,
              'timestamp': date.millisecondsSinceEpoch,
              'notes': '模拟数据 - ${date.toString()}',
            });
          }

          for (final record in recordsBatch) {
            await txn.insert(calculationRecordsTable, record);
          }
        });

        print('模拟数据插入完成');
      } else {
        print('数据库中已有数据，跳过模拟数据插入');
      }
    } catch (e) {
      print('插入模拟数据失败: $e');
    }
  }

  // 优化查询性能 - 使用 JOIN 减少查询次数
  Future<List<ParameterTable>> getParameterTables() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT 
        pt.id, pt.river_name, pt.river_code, pt.effective_date, pt.description,
        pp.water_level, pp.flow_rate
      FROM $parameterTable pt
      LEFT JOIN $parameterPointsTable pp ON pt.id = pp.parameter_table_id
      ORDER BY pt.effective_date DESC, pp.water_level ASC
    ''');

    // 将平面数据转换为嵌套结构
    final tablesMap = <int, ParameterTable>{};

    for (final row in result) {
      final tableId = row['id'] as int;

      if (!tablesMap.containsKey(tableId)) {
        tablesMap[tableId] = ParameterTable(
          id: tableId,
          riverName: row['river_name'] as String,
          riverCode: row['river_code'] as String,
          effectiveDate: DateTime.fromMillisecondsSinceEpoch(row['effective_date'] as int),
          points: [],
          description: row['description'] as String?,
        );
      }

      // 添加参数点（如果存在）
      if (row['water_level'] != null) {
        tablesMap[tableId]!.points.add(ParameterPoint(
          waterLevel: row['water_level'] as double,
          flowRate: row['flow_rate'] as double,
        ));
      }
    }

    return tablesMap.values.toList();
  }

  // ParameterTable 操作
  Future<int> insertParameterTable(ParameterTable table) async {
    final db = await database;

    return await db.transaction((txn) async {
      final tableId = await txn.insert(parameterTable, {
        'river_name': table.riverName,
        'river_code': table.riverCode,
        'effective_date': table.effectiveDate.millisecondsSinceEpoch,
        'description': table.description,
      });

      for (final point in table.points) {
        await txn.insert(parameterPointsTable, {
          'parameter_table_id': tableId,
          'water_level': point.waterLevel,
          'flow_rate': point.flowRate,
        });
      }

      return tableId;
    });
  }

  Future<ParameterTable?> getParameterTableByRiverCode(String riverCode) async {
    final db = await database;

    final tables = await db.query(
      parameterTable,
      where: 'river_code = ?',
      whereArgs: [riverCode],
      orderBy: 'effective_date DESC',
      limit: 1,
    );

    if (tables.isEmpty) return null;

    final table = tables.first;
    final points = await db.query(
      parameterPointsTable,
      where: 'parameter_table_id = ?',
      whereArgs: [table['id']],
      orderBy: 'water_level ASC',
    );

    return ParameterTable(
      id: table['id'] as int,
      riverName: table['river_name'] as String,
      riverCode: table['river_code'] as String,
      effectiveDate: DateTime.fromMillisecondsSinceEpoch(table['effective_date'] as int),
      points: points.map((p) => ParameterPoint(
        waterLevel: p['water_level'] as double,
        flowRate: p['flow_rate'] as double,
      )).toList(),
      description: table['description'] as String?,
    );
  }

  Future<int> deleteParameterTable(int id) async {
    final db = await database;
    return await db.delete(
      parameterTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CalculationRecord 操作
  Future<int> insertCalculationRecord(CalculationRecord record) async {
    final db = await database;
    return await db.insert(calculationRecordsTable, {
      'river_name': record.riverName,
      'river_code': record.riverCode,
      'water_level': record.waterLevel,
      'flow_rate': record.flowRate,
      'timestamp': record.timestamp.millisecondsSinceEpoch,
      'notes': record.notes,
    });
  }

  Future<List<CalculationRecord>> getCalculationRecords({
    DateTime? startDate,
    DateTime? endDate,
    String? riverCode,
    int limit = 100,
  }) async {
    final db = await database;

    String where = '1=1';
    List<Object?> whereArgs = [];

    if (startDate != null) {
      where += ' AND timestamp >= ?';
      whereArgs.add(startDate.millisecondsSinceEpoch);
    }

    if (endDate != null) {
      where += ' AND timestamp <= ?';
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }

    if (riverCode != null) {
      where += ' AND river_code = ?';
      whereArgs.add(riverCode);
    }

    final records = await db.query(
      calculationRecordsTable,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'timestamp DESC',
      limit: limit,
    );

    return records.map((r) => CalculationRecord(
      id: r['id'] as int?,
      riverName: r['river_name'] as String,
      riverCode: r['river_code'] as String,
      waterLevel: r['water_level'] as double,
      flowRate: r['flow_rate'] as double,
      timestamp: DateTime.fromMillisecondsSinceEpoch(r['timestamp'] as int),
      notes: r['notes'] as String?,
    )).toList();
  }

  Future<int> deleteCalculationRecord(int id) async {
    final db = await database;
    return await db.delete(
      calculationRecordsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 统计查询
  Future<Map<String, dynamic>> getStatistics(DateTime startDate, DateTime endDate) async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_records,
        AVG(water_level) as avg_water_level,
        AVG(flow_rate) as avg_flow_rate,
        MAX(flow_rate) as max_flow_rate,
        MIN(flow_rate) as min_flow_rate
      FROM $calculationRecordsTable
      WHERE timestamp BETWEEN ? AND ?
    ''', [startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch]);

    return result.isNotEmpty ? result.first : {
      'total_records': 0,
      'avg_water_level': 0.0,
      'avg_flow_rate': 0.0,
      'max_flow_rate': 0.0,
      'min_flow_rate': 0.0,
    };
  }

  // 获取所有记录的统计（不限制时间范围）
  Future<Map<String, dynamic>> getAllStatistics() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_records,
        AVG(water_level) as avg_water_level,
        AVG(flow_rate) as avg_flow_rate,
        MAX(flow_rate) as max_flow_rate,
        MIN(flow_rate) as min_flow_rate
      FROM $calculationRecordsTable
    ''');

    return result.isNotEmpty ? result.first : {
      'total_records': 0,
      'avg_water_level': 0.0,
      'avg_flow_rate': 0.0,
      'max_flow_rate': 0.0,
      'min_flow_rate': 0.0,
    };
  }

  // 获取趋势数据（按天分组的平均流量）
  Future<List<Map<String, dynamic>>> getTrendData(int days) async {
    final db = await database;

    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));

    final result = await db.rawQuery('''
      SELECT 
        date(timestamp / 1000, 'unixepoch') as date,
        AVG(flow_rate) as avg_flow_rate,
        COUNT(*) as record_count
      FROM $calculationRecordsTable
      WHERE timestamp >= ?
      GROUP BY date
      ORDER BY date ASC
    ''', [startDate.millisecondsSinceEpoch]);

    return result;
  }

  // 清空所有数据（用于测试）
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(calculationRecordsTable);
      await txn.delete(parameterPointsTable);
      await txn.delete(parameterTable);
    });
  }

  // 关闭数据库连接
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<int> updateParameterTable(ParameterTable table) async {
    final db = await database;

    return await db.transaction((txn) async {
      // 1. 更新参数表基本信息
      final updatedCount = await txn.update(
        parameterTable,
        {
          'river_name': table.riverName,
          'river_code': table.riverCode,
          'effective_date': table.effectiveDate.millisecondsSinceEpoch,
          'description': table.description,
        },
        where: 'id = ?',
        whereArgs: [table.id],
      );

      if (updatedCount == 0) {
        throw Exception('参数表不存在，更新失败');
      }

      // 2. 删除原有的参数点
      await txn.delete(
        parameterPointsTable,
        where: 'parameter_table_id = ?',
        whereArgs: [table.id],
      );

      // 3. 插入新的参数点
      for (final point in table.points) {
        await txn.insert(parameterPointsTable, {
          'parameter_table_id': table.id,
          'water_level': point.waterLevel,
          'flow_rate': point.flowRate,
        });
      }

      return updatedCount;
    });
  }

  // 添加获取单个参数表的方法
  Future<ParameterTable?> getParameterTableById(int id) async {
    final db = await database;

    final tables = await db.query(
      parameterTable,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (tables.isEmpty) return null;

    final table = tables.first;
    final points = await db.query(
      parameterPointsTable,
      where: 'parameter_table_id = ?',
      whereArgs: [table['id']],
      orderBy: 'water_level ASC',
    );

    return ParameterTable(
      id: table['id'] as int,
      riverName: table['river_name'] as String,
      riverCode: table['river_code'] as String,
      effectiveDate: DateTime.fromMillisecondsSinceEpoch(table['effective_date'] as int),
      points: points.map((p) => ParameterPoint(
        waterLevel: p['water_level'] as double,
        flowRate: p['flow_rate'] as double,
      )).toList(),
      description: table['description'] as String?,
    );
  }
} // DatabaseHelper 类的结束大括号