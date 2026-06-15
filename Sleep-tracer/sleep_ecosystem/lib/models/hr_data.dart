/// Heart rate data models.

class HeartRatePoint {
  final DateTime time;
  final int bpm;

  const HeartRatePoint({required this.time, required this.bpm});
}

class HRSession {
  final DateTime date;
  final int restingHR;
  final int maxHR;
  final int avgHR;
  final int minHR;
  final List<HeartRatePoint> dataPoints;

  const HRSession({
    required this.date,
    required this.restingHR,
    required this.maxHR,
    required this.avgHR,
    required this.minHR,
    required this.dataPoints,
  });

  String get hrZone {
    if (restingHR < 60) return 'Athletic';
    if (restingHR < 70) return 'Excellent';
    if (restingHR < 80) return 'Good';
    if (restingHR < 90) return 'Average';
    return 'Elevated';
  }
}
