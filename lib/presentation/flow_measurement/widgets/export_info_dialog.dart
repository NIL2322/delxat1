import 'package:flutter/material.dart';

class ExportInfoDialog extends StatefulWidget {
  final String initialChannelName;
  final String initialMeasurer;
  final String initialCalculator;

  const ExportInfoDialog({
    super.key,
    this.initialChannelName = "肖塔",
    this.initialMeasurer = "",
    this.initialCalculator = "",
  });

  @override
  State<ExportInfoDialog> createState() => _ExportInfoDialogState();
}

class _ExportInfoDialogState extends State<ExportInfoDialog> {
  late TextEditingController _channelNameController;
  late TextEditingController _measurerController;
  late TextEditingController _calculatorController;

  @override
  void initState() {
    super.initState();
    _channelNameController = TextEditingController(text: widget.initialChannelName);
    _measurerController = TextEditingController(text: widget.initialMeasurer);
    _calculatorController = TextEditingController(text: widget.initialCalculator);
  }

  @override
  void dispose() {
    _channelNameController.dispose();
    _measurerController.dispose();
    _calculatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('导出信息'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _channelNameController,
              decoration: const InputDecoration(
                labelText: '渠道名称',
                hintText: '请输入渠道名称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _measurerController,
              decoration: const InputDecoration(
                labelText: '施测人',
                hintText: '请输入施测人姓名',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _calculatorController,
              decoration: const InputDecoration(
                labelText: '计算人',
                hintText: '请输入计算人姓名',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '系统时间信息',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('开始时间: ${_getFormattedTime(DateTime.now())}'),
                  Text('结束时间: ${_getFormattedTime(DateTime.now().add(const Duration(minutes: 30)))}'),
                  Text('平均时间: ${_getFormattedTime(DateTime.now().add(const Duration(minutes: 15)))}'),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_channelNameController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请输入渠道名称')),
              );
              return;
            }
            if (_measurerController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请输入施测人')),
              );
              return;
            }
            if (_calculatorController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请输入计算人')),
              );
              return;
            }

            Navigator.of(context).pop(ExportInfoResult(
              channelName: _channelNameController.text,
              measurer: _measurerController.text,
              calculator: _calculatorController.text,
            ));
          },
          child: const Text('确认导出'),
        ),
      ],
    );
  }

  String _getFormattedTime(DateTime time) {
    return '${time.year}年${time.month}月${time.day}日${time.hour}时${time.minute}分';
  }
}

class ExportInfoResult {
  final String channelName;
  final String measurer;
  final String calculator;

  ExportInfoResult({
    required this.channelName,
    required this.measurer,
    required this.calculator,
  });
}