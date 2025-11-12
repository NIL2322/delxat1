import 'package:flutter/material.dart';

class TotalFlowCard extends StatelessWidget {
  final double totalFlow;

  const TotalFlowCard({super.key, required this.totalFlow});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue[50], // 这里使用了非常量，所以不能使用const
      margin: EdgeInsets.all(16), // 这里使用const EdgeInsets.all(16)是可以的，因为EdgeInsets.all(16)是常量
      child: Padding(
        padding: EdgeInsets.all(20.0), // 同样，这里使用const也是可以的，但是因为Card的color不是常量，所以整个Card不能是const，因此这里也不能用const
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '总流量',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '所有河道流量之和',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[700], // 这里不是常量
                  ),
                ),
              ],
            ),
            Text(
              '${totalFlow.toStringAsFixed(2)} m³/s',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}