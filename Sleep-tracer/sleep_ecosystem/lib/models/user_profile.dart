/// User profile and goal settings data models.

class UserProfile {
  final String name;
  final String email;
  final double heightCm;
  final double weightKg;
  final GoalSettings goals;

  const UserProfile({
    this.name = '',
    this.email = '',
    this.heightCm = 170.0,
    this.weightKg = 70.0,
    this.goals = const GoalSettings(),
  });

  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  String get bmiCategory {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  UserProfile copyWith({
    String? name,
    String? email,
    double? heightCm,
    double? weightKg,
    GoalSettings? goals,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goals: goals ?? this.goals,
    );
  }
}

class GoalSettings {
  final double sleepTarget; // hours
  final String targetBedtime; // HH:MM
  final bool trackSleep;
  final bool trackVitals;
  final bool trackBmi;
  final String sleepGoalType; // 'general', 'hrv', 'habits', 'morning'

  const GoalSettings({
    this.sleepTarget = 8.0,
    this.targetBedtime = '22:30',
    this.trackSleep = true,
    this.trackVitals = false,
    this.trackBmi = false,
    this.sleepGoalType = 'general',
  });

  GoalSettings copyWith({
    double? sleepTarget,
    String? targetBedtime,
    bool? trackSleep,
    bool? trackVitals,
    bool? trackBmi,
    String? sleepGoalType,
  }) {
    return GoalSettings(
      sleepTarget: sleepTarget ?? this.sleepTarget,
      targetBedtime: targetBedtime ?? this.targetBedtime,
      trackSleep: trackSleep ?? this.trackSleep,
      trackVitals: trackVitals ?? this.trackVitals,
      trackBmi: trackBmi ?? this.trackBmi,
      sleepGoalType: sleepGoalType ?? this.sleepGoalType,
    );
  }
}

class LeaderboardEntry {
  final String name;
  final String initials;
  final int sleepScore;
  final int streak;
  final int rank;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.name,
    required this.initials,
    required this.sleepScore,
    required this.streak,
    required this.rank,
    this.isCurrentUser = false,
  });
}
