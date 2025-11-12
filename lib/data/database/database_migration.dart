import 'package:sqflite/sqflite.dart';

class DatabaseMigration {
  static const List<Migration> migrations = [
    Migration(
      version: 1,
      migrate: _migrateV1,
    ),
    Migration(
      version: 2,
      migrate: _migrateV2,
    ),
  ];

  static Future<void> _migrateV1(Database db) async {
    // 初始版本已经在DatabaseHelper中创建
    await db.execute('''
      CREATE TABLE IF NOT EXISTS parameter_tables (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        river_name TEXT NOT NULL,
        river_code TEXT NOT NULL,
        effective_date INTEGER NOT NULL,
        UNIQUE(river_code, effective_date)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS parameter_points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        parameter_table_id INTEGER NOT NULL,
        water_level REAL NOT NULL,
        flow_rate REAL NOT NULL,
        FOREIGN KEY (parameter_table_id) REFERENCES parameter_tables (id) ON DELETE CASCADE,
        UNIQUE(parameter_table_id, water_level)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS calculation_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        river_name TEXT NOT NULL,
        river_code TEXT NOT NULL,
        water_level REAL NOT NULL,
        flow_rate REAL NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');
  }

  static Future<void> _migrateV2(Database db) async {
    // 版本2：添加计算备注字段
    await db.execute('''
      ALTER TABLE calculation_records ADD COLUMN notes TEXT
    ''');

    // 版本2：添加参数表描述字段
    await db.execute('''
      ALTER TABLE parameter_tables ADD COLUMN description TEXT
    ''');

    // 创建新索引
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_records_notes ON calculation_records (notes)
    ''');
  }
}

class Migration {
  final int version;
  final Future<void> Function(Database db) migrate;

  const Migration({
    required this.version,
    required this.migrate,
  });
}