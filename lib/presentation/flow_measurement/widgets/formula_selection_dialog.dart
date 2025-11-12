import 'package:flutter/material.dart';
import '../../../../domain/entities/velocity_formula.dart';
import '../../../../domain/services/formula_library.dart';

class FormulaSelectionDialog extends StatefulWidget {
  final VelocityFormula currentFormula;
  final Function(VelocityFormula) onFormulaSelected;

  const FormulaSelectionDialog({
    Key? key,
    required this.currentFormula,
    required this.onFormulaSelected,
  }) : super(key: key);

  @override
  _FormulaSelectionDialogState createState() => _FormulaSelectionDialogState();
}

class _FormulaSelectionDialogState extends State<FormulaSelectionDialog> {
  List<VelocityFormula> _allFormulas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFormulas();
  }

  Future<void> _loadFormulas() async {
    try {
      final formulas = await FormulaLibrary.getAllFormulas();
      setState(() {
        _allFormulas = formulas;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // 如果加载失败，使用预定义公式作为备选
      _allFormulas = FormulaLibrary.predefinedFormulas;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('选择流速计算公式'),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _buildFormulaList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
      ],
    );
  }

  Widget _buildFormulaList() {
    if (_allFormulas.isEmpty) {
      return const Center(
        child: Text('没有可用的计算公式'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: _allFormulas.length,
      itemBuilder: (context, index) {
        final formula = _allFormulas[index];
        final isCustom = formula.id.startsWith('custom_');

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          color: formula.id == widget.currentFormula.id
              ? Colors.blue.withOpacity(0.1)
              : null,
          child: ListTile(
            title: Row(
              children: [
                Text(formula.displayName),
                if (isCustom) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '自定义',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formula.description),
                const SizedBox(height: 4),
                Text(
                  '表达式: V = ${formula.formula}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'Monospace',
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            trailing: formula.id == widget.currentFormula.id
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
              widget.onFormulaSelected(formula);
              Navigator.pop(context);
            },
          ),
        );
      },
    );
  }
}