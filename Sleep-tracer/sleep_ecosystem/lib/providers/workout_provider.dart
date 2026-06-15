import 'package:flutter/material.dart';
import '../models/workout_data.dart';

class ScheduledWorkout {
  final String id;
  final String time;
  final String activity;
  final int duration;
  final String intensity;
  final bool isCompleted;

  const ScheduledWorkout({
    required this.id,
    required this.time,
    required this.activity,
    required this.duration,
    required this.intensity,
    this.isCompleted = false,
  });

  ScheduledWorkout copyWith({bool? isCompleted}) {
    return ScheduledWorkout(
      id: id,
      time: time,
      activity: activity,
      duration: duration,
      intensity: intensity,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Manages workout sessions, caloric burn data, strain calculations, and schedule.
class WorkoutProvider with ChangeNotifier {
  // ─── SELECTED DAY ─────────────────────────────────────────────────
  int _selectedDayDate = 16;
  bool _restDaysActive = false;

  int get selectedDayDate => _selectedDayDate;
  bool get restDaysActive => _restDaysActive;

  void selectDay(int date) {
    _selectedDayDate = date;
    notifyListeners();
  }

  void toggleRestDays() {
    _restDaysActive = !_restDaysActive;
    notifyListeners();
  }

  // ─── RECOVERY & STRAIN (dynamic — computed from logged sessions) ────

  /// Total active kcal burned today from all completed sessions.
  int get dailyCaloriesBurned {
    final completed = _sessions.where((s) => s.isCompleted).toList();
    if (completed.isEmpty) return 0;
    return completed.map((s) => s.caloriesBurned).reduce((a, b) => a + b);
  }

  /// Strain score 0–21 mapped from daily calorie burn (0–1200 kcal range).
  double get activeStrain {
    final cals = dailyCaloriesBurned;
    return (cals / 1200.0 * 21.0).clamp(0.0, 21.0);
  }

  /// Recovery score 60–100 — inversely proportional to strain.
  int get recoveryScore {
    final strainRatio = activeStrain / 21.0;
    return (100.0 - (strainRatio * 38.0)).clamp(60.0, 100.0).round();
  }

  /// Daily activity burn history — today's entry updates dynamically.
  Map<String, int> get dailyExpenditure {
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final todayIdx = DateTime.now().weekday - 1; // Mon=0 … Sun=6
    final todayKey = dayNames[todayIdx];
    final base = <String, int>{
      'Mon': 2450,
      'Tue': 2680,
      'Wed': 2320,
      'Thu': 2580,
      'Fri': 2750,
      'Sat': 2200,
      'Sun': 2380,
    };
    // Override today's value with the real computed active burn
    base[todayKey] = (2030 + dailyCaloriesBurned).clamp(2030, 5000);
    return base;
  }

  // ─── WEEKLY TIMELINE SCHEDULE ─────────────────────────────────────
  final Map<String, List<ScheduledWorkout>> _schedule = {
    'Mon': [
      const ScheduledWorkout(id: 'm1', time: '07:30', activity: 'Morning Cardio Run', duration: 40, intensity: 'Zone 2', isCompleted: true),
      const ScheduledWorkout(id: 'm2', time: '18:00', activity: 'Upper Body Hypertrophy', duration: 50, intensity: 'High', isCompleted: false),
    ],
    'Tue': [
      const ScheduledWorkout(id: 't1', time: '08:00', activity: 'HIIT Metabolic Conditioning', duration: 30, intensity: 'Peak', isCompleted: true),
    ],
    'Wed': [
      const ScheduledWorkout(id: 'w1', time: '17:30', activity: 'Lower Body Strength', duration: 60, intensity: 'High', isCompleted: false),
      const ScheduledWorkout(id: 'w2', time: '20:30', activity: 'Mobility & Stretching', duration: 20, intensity: 'Low', isCompleted: false),
    ],
    'Thu': [
      const ScheduledWorkout(id: 'th1', time: '07:30', activity: 'Steady State Cycling', duration: 45, intensity: 'Moderate', isCompleted: true),
    ],
    'Fri': [
      const ScheduledWorkout(id: 'f1', time: '17:00', activity: 'Full Body Compound Lift', duration: 55, intensity: 'Peak', isCompleted: false),
    ],
    'Sat': [], // Rest Day
    'Sun': [
      const ScheduledWorkout(id: 's1', time: '09:00', activity: 'Active Recovery Yoga', duration: 45, intensity: 'Low', isCompleted: false),
    ],
  };

  Map<String, List<ScheduledWorkout>> get schedule => _schedule;

  void toggleWorkoutCompletion(String day, String id) {
    final list = _schedule[day];
    if (list != null) {
      final index = list.indexWhere((w) => w.id == id);
      if (index >= 0) {
        list[index] = list[index].copyWith(isCompleted: !list[index].isCompleted);
        notifyListeners();
      }
    }
  }

  // ─── ACTIVE WORKOUT SESSIONS ─────────────────────────────────────────────
  final List<WorkoutSession> _sessions = [
    WorkoutSession(
      id: '1',
      name: 'Strength Training - Upper Body',
      type: WorkoutType.strength,
      durationMinutes: 45,
      caloriesBurned: 320,
      avgHeartRate: 135,
      scheduledAt: DateTime.now().subtract(const Duration(hours: 8)),
      isCompleted: true,
    ),
    WorkoutSession(
      id: '2',
      name: 'Cardio - Zone 2 Run',
      type: WorkoutType.cardio,
      durationMinutes: 30,
      caloriesBurned: 280,
      avgHeartRate: 148,
      scheduledAt: DateTime.now().add(const Duration(hours: 4)),
      isCompleted: false,
    ),
    WorkoutSession(
      id: '3',
      name: 'Evening Yoga Flow',
      type: WorkoutType.yoga,
      durationMinutes: 20,
      caloriesBurned: 85,
      avgHeartRate: 95,
      scheduledAt: DateTime.now().add(const Duration(hours: 8)),
      isCompleted: false,
    ),
  ];

  List<WorkoutSession> get sessions => List.unmodifiable(_sessions);

  // ─── DAILY BURN DATA ──────────────────────────────────────────────
  final List<DailyBurn> _weeklyBurn = const [
    DailyBurn(dayLabel: 'Mon', totalCalories: 2450, activeCalories: 420, restCalories: 2030),
    DailyBurn(dayLabel: 'Tue', totalCalories: 2680, activeCalories: 650, restCalories: 2030),
    DailyBurn(dayLabel: 'Wed', totalCalories: 2320, activeCalories: 290, restCalories: 2030),
    DailyBurn(dayLabel: 'Thu', totalCalories: 2580, activeCalories: 550, restCalories: 2030),
    DailyBurn(dayLabel: 'Fri', totalCalories: 2750, activeCalories: 720, restCalories: 2030),
    DailyBurn(dayLabel: 'Sat', totalCalories: 2200, activeCalories: 170, restCalories: 2030),
    DailyBurn(dayLabel: 'Sun', totalCalories: 2380, activeCalories: 350, restCalories: 2030),
  ];

  List<DailyBurn> get weeklyBurn => _weeklyBurn;

  int get totalWeeklyCalories =>
      _weeklyBurn.map((d) => d.totalCalories).reduce((a, b) => a + b);

  int get totalActiveCalories =>
      _weeklyBurn.map((d) => d.activeCalories).reduce((a, b) => a + b);

  // ─── STRAIN CALCULATION ───────────────────────────────────────────
  StrainLevel computeStrain(double sleepDebt) {
    if (sleepDebt <= 0) return StrainLevel.minimal;
    if (sleepDebt <= 0.5) return StrainLevel.low;
    if (sleepDebt <= 1.5) return StrainLevel.moderate;
    if (sleepDebt <= 3.0) return StrainLevel.high;
    return StrainLevel.overreaching;
  }

  String strainAdvice(StrainLevel level) {
    switch (level) {
      case StrainLevel.minimal:
        return 'Peak Performance Window — Full intensity recommended.';
      case StrainLevel.low:
        return 'Good Recovery — Standard training load is safe.';
      case StrainLevel.moderate:
        return 'Moderate Deficit — Consider reducing volume by 20%.';
      case StrainLevel.high:
        return 'High Sleep Debt — Light activity only. Focus on recovery.';
      case StrainLevel.overreaching:
        return 'Critical Recovery Needed — Rest day strongly recommended.';
    }
  }

  Color strainColor(StrainLevel level) {
    switch (level) {
      case StrainLevel.minimal:
        return const Color(0xFF22C55E);
      case StrainLevel.low:
        return const Color(0xFF00E5FF);
      case StrainLevel.moderate:
        return const Color(0xFFF59E0B);
      case StrainLevel.high:
        return const Color(0xFFEF4444);
      case StrainLevel.overreaching:
        return const Color(0xFFDC2626);
    }
  }

  // ─── ACTIONS ──────────────────────────────────────────────────────
  void toggleSessionComplete(String id) {
    final idx = _sessions.indexWhere((s) => s.id == id);
    if (idx >= 0) {
      _sessions[idx] = _sessions[idx].copyWith(
        isCompleted: !_sessions[idx].isCompleted,
      );
      notifyListeners();
    }
  }

  void addSession(WorkoutSession session) {
    _sessions.add(session);
    notifyListeners();
  }

  void logWorkout(String type, int durationMinutes) {
    final workoutTypeMap = {
      'Running': WorkoutType.cardio,
      'Cycling': WorkoutType.cardio,
      'Swimming': WorkoutType.cardio,
      'Strength': WorkoutType.strength,
      'Yoga': WorkoutType.yoga,
      'HIIT': WorkoutType.hiit,
    };
    final wType = workoutTypeMap[type] ?? WorkoutType.cardio;

    // MET-based calorie calculation (body weight assumed 70 kg)
    double met;
    final int avgHR;
    final tLower = type.toLowerCase();
    if (tLower.contains('hiit')) {
      met = 12.0; avgHR = 165;
    } else if (tLower.contains('run') || tLower.contains('cardio')) {
      met = 10.0; avgHR = 150;
    } else if (tLower.contains('cycl') || tLower.contains('bike')) {
      met = 7.5; avgHR = 140;
    } else if (tLower.contains('swim')) {
      met = 8.0; avgHR = 145;
    } else if (tLower.contains('strength')) {
      met = 6.0; avgHR = 130;
    } else if (tLower.contains('yoga') || tLower.contains('stretch')) {
      met = 2.5; avgHR = 90;
    } else {
      met = 8.0; avgHR = 140;
    }

    // kcal = MET × weight(kg) × time(h)
    final calories = (met * 70.0 * (durationMinutes / 60.0)).round().clamp(50, 1500);

    _sessions.add(WorkoutSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: type,
      type: wType,
      durationMinutes: durationMinutes,
      caloriesBurned: calories,
      avgHeartRate: avgHR,
      scheduledAt: DateTime.now(),
      isCompleted: true,
    ));
    notifyListeners();
  }
}

