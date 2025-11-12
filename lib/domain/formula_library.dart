import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'entities/velocity_formula.dart';

class FormulaLibrary {
  static final List<VelocityFormula> predefinedFormulas = [
    VelocityFormula(
      id: 'lj20a_standard',
      name: 'lj20a_standard',
      displayName: 'LJ20A标准公式',
      formula: 'a * (N / T) + b',
      description: 'LJ20A型流速仪标准计算公式，适用于大多数水文测量场景',
      variables: [
        FormulaVariable(
          symbol: 'a',
          name: '系数a',
          defaultValue: 0.1968,
          unit: '',
          description: '流速仪线性系数',
        ),
        FormulaVariable(
          symbol: 'b',
          name: '常数b',
          defaultValue: 0.0088,
          unit: 'm/s',
          description: '流速仪常数项',
        ),
      ],
    ),
    VelocityFormula(
      id: 'ls78_formula',
      name: 'ls78_formula',
      displayName: 'LS78型公式',
      formula: 'a * (N / T) + b',
      description: 'LS78型流速仪专用计算公式',
      variables: [
        FormulaVariable(
          symbol: 'a',
          name: '系数a',
          defaultValue: 0.198,
          unit: '',
          description: 'LS78型流速仪系数',
        ),
        FormulaVariable(
          symbol: 'b',
          name: '常数b',
          defaultValue: 0.005,
          unit: 'm/s',
          description: 'LS78型流速仪常数',
        ),
      ],
    ),
    VelocityFormula(
      id: 'ls45_formula',
      name: 'ls45_formula',
      displayName: 'LS45型公式',
      formula: 'a * (N / T) + b',
      description: 'LS45型低速流速仪计算公式',
      variables: [
        FormulaVariable(
          symbol: 'a',
          name: '系数a',
          defaultValue: 0.195,
          unit: '',
          description: 'LS45型流速仪系数',
        ),
        FormulaVariable(
          symbol: 'b',
          name: '常数b',
          defaultValue: 0.003,
          unit: 'm/s',
          description: 'LS45型流速仪常数',
        ),
      ],
    ),
  ];

  // 获取所有公式（预定义 + 自定义）
  static Future<List<VelocityFormula>> getAllFormulas() async {
    final customFormulas = await _loadCustomFormulas();
    return [...predefinedFormulas, ...customFormulas];
  }

  // 根据ID查找公式
  static Future<VelocityFormula?> findFormulaById(String id) async {
    final allFormulas = await getAllFormulas();
    try {
      return allFormulas.firstWhere((formula) => formula.id == id);
    } catch (e) {
      return null;
    }
  }

  // 获取默认公式
  static VelocityFormula getDefaultFormula() {
    return predefinedFormulas.first;
  }

  // 验证公式是否存在
  static Future<bool> formulaExists(String id) async {
    final allFormulas = await getAllFormulas();
    return allFormulas.any((formula) => formula.id == id);
  }

  // ==================== 简化的自定义公式管理 ====================

  // 加载自定义公式
  static Future<List<VelocityFormula>> _loadCustomFormulas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customFormulasJson = prefs.getStringList('custom_velocity_formulas') ?? [];

      return customFormulasJson
          .map((json) => VelocityFormula.fromMap(jsonDecode(json)))
          .toList();
    } catch (e) {
      print('加载自定义公式失败: $e');
      return [];
    }
  }

  // 保存自定义公式
  static Future<void> saveCustomFormula(VelocityFormula formula) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customFormulasJson = prefs.getStringList('custom_velocity_formulas') ?? [];

      // 检查是否已存在相同ID的公式
      final existingIndex = customFormulasJson.indexWhere((json) {
        final existingFormula = VelocityFormula.fromMap(jsonDecode(json));
        return existingFormula.id == formula.id;
      });

      final formulaJson = jsonEncode(formula.toMap());

      if (existingIndex >= 0) {
        // 更新现有公式
        customFormulasJson[existingIndex] = formulaJson;
      } else {
        // 添加新公式
        customFormulasJson.add(formulaJson);
      }

      await prefs.setStringList('custom_velocity_formulas', customFormulasJson);
    } catch (e) {
      throw Exception('保存自定义公式失败: $e');
    }
  }

  // 删除自定义公式
  static Future<void> deleteCustomFormula(String formulaId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customFormulasJson = prefs.getStringList('custom_velocity_formulas') ?? [];

      customFormulasJson.removeWhere((json) {
        final formula = VelocityFormula.fromMap(jsonDecode(json));
        return formula.id == formulaId;
      });

      await prefs.setStringList('custom_velocity_formulas', customFormulasJson);
    } catch (e) {
      throw Exception('删除自定义公式失败: $e');
    }
  }

  // 简化的自定义公式创建 - 只需要名称和a、b系数
  static VelocityFormula createCustomFormula({
    required String displayName,
    required double a,
    required double b,
  }) {
    return VelocityFormula(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: 'custom_${displayName.toLowerCase().replaceAll(' ', '_')}',
      displayName: displayName,
      formula: 'a * (N / T) + b', // 固定公式格式
      description: '自定义流速计算公式: $displayName',
      variables: [
        FormulaVariable(
          symbol: 'a',
          name: '系数a',
          defaultValue: a,
          unit: '',
          description: '线性系数',
        ),
        FormulaVariable(
          symbol: 'b',
          name: '常数b',
          defaultValue: b,
          unit: 'm/s',
          description: '常数项',
        ),
      ],
    );
  }

  // 获取默认的公式变量值 - 增强安全性
  static Map<String, double> getDefaultFormulaVariables(VelocityFormula formula) {
    final variables = <String, double>{};
    for (final variable in formula.variables) {
      // 确保默认值不为null
      final defaultValue = variable.defaultValue ?? 0.0;
      variables[variable.symbol] = defaultValue;
    }
    return variables;
  }
}