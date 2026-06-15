/// Workout and strain tracking data models.

enum WorkoutType { strength, cardio, yoga, hiit, stretching, rest }

enum StrainLevel { minimal, low, moderate, high, overreaching }

class WorkoutSession {
  final String id;
  final String name;
  final WorkoutType type;
  final int durationMinutes;
  final int caloriesBurned;
  final int avgHeartRate;
  final DateTime scheduledAt;
  final bool isCompleted;
  final String? notes;

  const WorkoutSession({
    required this.id,
    required this.name,
    required this.type,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.avgHeartRate,
    required this.scheduledAt,
    this.isCompleted = false,
    this.notes,
  });

  String get typeEmoji {
    switch (type) {
      case WorkoutType.strength:
        return '🏋️';
      case WorkoutType.cardio:
        return '🏃';
      case WorkoutType.yoga:
        return '🧘';
      case WorkoutType.hiit:
        return '⚡';
      case WorkoutType.stretching:
        return '🤸';
      case WorkoutType.rest:
        return '🛌';
    }
  }

  String get typeLabel {
    switch (type) {
      case WorkoutType.strength:
        return 'Strength';
      case WorkoutType.cardio:
        return 'Cardio';
      case WorkoutType.yoga:
        return 'Yoga';
      case WorkoutType.hiit:
        return 'HIIT';
      case WorkoutType.stretching:
        return 'Stretching';
      case WorkoutType.rest:
        return 'Rest Day';
    }
  }

  WorkoutSession copyWith({bool? isCompleted}) => WorkoutSession(
        id: id,
        name: name,
        type: type,
        durationMinutes: durationMinutes,
        caloriesBurned: caloriesBurned,
        avgHeartRate: avgHeartRate,
        scheduledAt: scheduledAt,
        isCompleted: isCompleted ?? this.isCompleted,
        notes: notes,
      );
}

class DailyBurn {
  final String dayLabel;
  final int totalCalories;
  final int activeCalories;
  final int restCalories;

  const DailyBurn({
    required this.dayLabel,
    required this.totalCalories,
    required this.activeCalories,
    required this.restCalories,
  });
}
