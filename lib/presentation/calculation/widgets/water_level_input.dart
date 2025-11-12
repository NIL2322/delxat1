import 'package:flutter/material.dart';
import '../../../domain/entities/vertical_line.dart';

class VerticalLineInput extends StatefulWidget {
  final VerticalLine? initialData;
  final Function(VerticalLine) onSave;
  final Function() onCancel;

  const VerticalLineInput({
    Key? key,
    this.initialData,
    required this.onSave,
    required this.onCancel,
  }) : super(key: key);

  @override
  _VerticalLineInputState createState() => _VerticalLineInputState();
}

class _VerticalLineInputState extends State<VerticalLineInput> {
  final _formKey = GlobalKey<FormState>();
  final _lineNumberController = TextEditingController();
  final _startDistanceController = TextEditingController();
  final _waterDepthController = TextEditingController();
  final _revolutionCountController = TextEditingController();
  final _durationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _lineNumberController.text = widget.initialData!.lineNumber;
      _startDistanceController.text = widget.initialData!.startDistance.toString();
      _waterDepthController.text = widget.initialData!.waterDepth.toString();

      if (widget.initialData!.velocityData != null) {
        _revolutionCountController.text = widget.initialData!.velocityData!.totalRevolutions.toString();
        _durationController.text = widget.initialData!.velocityData!.totalTime.toString();
      }
    }
  }

  @override
  void dispose() {
    _lineNumberController.dispose();
    _startDistanceController.dispose();
    _waterDepthController.dispose();
    _revolutionCountController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final lineNumber = _lineNumberController.text;
      final startDistance = double.parse(_startDistanceController.text);
      final waterDepth = double.parse(_waterDepthController.text);

      // 修复：正确创建 VelocityData 对象
      final velocityData = VelocityData(
        totalRevolutions: int.tryParse(_revolutionCountController.text) ?? 0,
        totalTime: double.tryParse(_durationController.text) ?? 0.0,
      );

      final verticalLine = VerticalLine(
        lineNumber: lineNumber,
        startDistance: startDistance,
        waterDepth: waterDepth,
        velocityData: velocityData,
      );

      widget.onSave(verticalLine);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialData == null ? '添加垂线' : '编辑垂线'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _lineNumberController,
                decoration: InputDecoration(labelText: '垂线编号'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入垂线编号';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _startDistanceController,
                decoration: InputDecoration(labelText: '起点距 (m)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入起点距';
                  }
                  if (double.tryParse(value) == null) {
                    return '请输入有效的数字';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _waterDepthController,
                decoration: InputDecoration(labelText: '水深 (m)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入水深';
                  }
                  if (double.tryParse(value) == null) {
                    return '请输入有效的数字';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _revolutionCountController,
                decoration: InputDecoration(labelText: '总转数'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _durationController,
                decoration: InputDecoration(labelText: '测速时长 (s)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onCancel,
          child: Text('取消'),
        ),
        ElevatedButton(
          onPressed: _saveForm,
          child: Text('保存'),
        ),
      ],
    );
  }
}