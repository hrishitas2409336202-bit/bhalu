/// Sleep data models for the Advanced Health & Sleep Ecosystem.

enum SleepStage { awake, light, deep, rem }

class SleepStagePoint {
  final DateTime time;
  final SleepStage stage;

  const SleepStagePoint({required this.time, required this.stage});

  double get stageValue {
    switch (stage) {
      case SleepStage.awake:
        return 3.0;
      case SleepStage.rem:
        return 2.0;
      case SleepStage.light:
        return 1.0;
      case SleepStage.deep:
        return 0.0;
    }
  }
}

class SleepSession {
  final DateTime bedtime;
  final DateTime wakeTime;
  final List<SleepStagePoint> stages;
  final double totalHours;
  final int efficiency;
  final int score;

  const SleepSession({
    required this.bedtime,
    required this.wakeTime,
    required this.stages,
    required this.totalHours,
    required this.efficiency,
    required this.score,
  });
}

class SleepLog {
  final String day;
  final double hours;
  final int efficiency;
  final int score;
  final String mood;
  final int energy;
  final String notes;
  final DateTime? timestamp;

  const SleepLog({
    required this.day,
    required this.hours,
    required this.efficiency,
    required this.score,
    required this.mood,
    required this.energy,
    this.notes = '',
    this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'hours': hours,
        'efficiency': efficiency,
        'score': score,
        'mood': mood,
        'energy': energy,
        'notes': notes,
      };

  SleepLog copyWith({
    String? day,
    double? hours,
    int? efficiency,
    int? score,
    String? mood,
    int? energy,
    String? notes,
    DateTime? timestamp,
  }) {
    return SleepLog(
      day: day ?? this.day,
      hours: hours ?? this.hours,
      efficiency: efficiency ?? this.efficiency,
      score: score ?? this.score,
      mood: mood ?? this.mood,
      energy: energy ?? this.energy,
      notes: notes ?? this.notes,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

class HabitState {
  int caffeine;
  double screenTime;
  int water;
  bool meditated;
  bool exercise;

  HabitState({
    this.caffeine = 2,
    this.screenTime = 3.5,
    this.water = 1200,
    this.meditated = false,
    this.exercise = false,
  });

  HabitState clone() => HabitState(
        caffeine: caffeine,
        screenTime: screenTime,
        water: water,
        meditated: meditated,
        exercise: exercise,
      );
}

class SleepBadge {
  final String title;
  final String description;
  final String iconName;
  bool isUnlocked;

  SleepBadge({
    required this.title,
    required this.description,
    required this.iconName,
    this.isUnlocked = false,
  });
}
