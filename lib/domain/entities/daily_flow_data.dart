class DailyFlowData {
  final DateTime date;
  final double flowRate;

  const DailyFlowData(this.date, this.flowRate);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DailyFlowData &&
        other.date == date &&
        other.flowRate == flowRate;
  }

  @override
  int get hashCode => date.hashCode ^ flowRate.hashCode;

  @override
  String toString() {
    return 'DailyFlowData(date: $date, flowRate: $flowRate)';
  }
}