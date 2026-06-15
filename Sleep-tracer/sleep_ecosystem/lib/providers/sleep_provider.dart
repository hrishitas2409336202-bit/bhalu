import 'dart:math';
import 'package:flutter/material.dart';
import '../models/sleep_data.dart';
import '../models/hr_data.dart';

/// Manages all sleep tracking state: scores, logs, stages, heart rate data.
class SleepProvider with ChangeNotifier {
  // ─── SLEEP SCORE ──────────────────────────────────────────────────
  int _sleepScore = 82;
  int get sleepScore => _sleepScore;

  String get scoreGrade {
    if (_sleepScore >= 90) return 'Excellent';
    if (_sleepScore >= 75) return 'Good';
    if (_sleepScore >= 60) return 'Fair';
    return 'Poor';
  }

  // ─── SLEEP LOGS ───────────────────────────────────────────────────
  final List<SleepLog> _logs = [
    SleepLog(day: 'Mon', hours: 7.2, efficiency: 85, score: 76, mood: '😐', energy: 3),
    SleepLog(day: 'Tue', hours: 8.0, efficiency: 92, score: 88, mood: '🙂', energy: 4),
    SleepLog(day: 'Wed', hours: 6.5, efficiency: 78, score: 65, mood: '😴', energy: 2),
    SleepLog(day: 'Thu', hours: 7.8, efficiency: 89, score: 82, mood: '🙂', energy: 4),
    SleepLog(day: 'Fri', hours: 8.2, efficiency: 94, score: 91, mood: '😀', energy: 5),
  ];

  List<SleepLog> get logs => List.unmodifiable(_logs);

  // ─── HABITS & STREAKS ─────────────────────────────────────────────
  final HabitState _habits = HabitState();
  final Map<String, int> _streaks = {
    'caffeine': 4, 'sleep': 3, 'meditation': 1, 'water': 5,
  };

  HabitState get habits => _habits;
  Map<String, int> get streaks => Map.unmodifiable(_streaks);

  // ─── BADGES ───────────────────────────────────────────────────────
  final List<SleepBadge> _badges = [
    SleepBadge(title: 'Sleep Hero', description: 'Maintain score > 80 for 3 days', iconName: 'star', isUnlocked: true),
    SleepBadge(title: 'No Buzz Shield', description: 'Keep caffeine ≤ 2 cups', iconName: 'shield', isUnlocked: false),
    SleepBadge(title: 'Hydro Expert', description: 'Log 2000ml water in a day', iconName: 'water', isUnlocked: false),
    SleepBadge(title: 'Circadian Legend', description: 'Complete 7 days logs', iconName: 'trophy', isUnlocked: false),
  ];

  List<SleepBadge> get badges => _badges;

  // ─── COMPUTED METRICS ─────────────────────────────────────────────
  double get averageHours {
    if (_logs.isEmpty) return 0.0;
    return _logs.map((l) => l.hours).reduce((a, b) => a + b) / _logs.length;
  }

  int get averageEfficiency {
    if (_logs.isEmpty) return 0;
    return (_logs.map((l) => l.efficiency).reduce((a, b) => a + b) / _logs.length).round();
  }

  double sleepDebt(double target) => (target - averageHours).clamp(0.0, 10.0);

  // ─── HEART RATE DATA (Mock) ───────────────────────────────────────
  HRSession? _latestHR;
  HRSession? get latestHR => _latestHR;

  List<HeartRatePoint> _hrTimeline = [];
  List<HeartRatePoint> get hrTimeline => _hrTimeline;

  // ─── SLEEP STAGE DATA (Mock for hypnogram) ────────────────────────
  List<SleepStagePoint> _stageTimeline = [];
  List<SleepStagePoint> get stageTimeline => _stageTimeline;

  // ─── ACTIVE SLEEP SESSION ─────────────────────────────────────────
  DateTime? _sleepStartTime;
  DateTime? get sleepStartTime => _sleepStartTime;
  bool get isSleepSessionActive => _sleepStartTime != null;

  void startSleepSession() {
    _sleepStartTime = DateTime.now();
    notifyListeners();
  }

  void endSleepSession() {
    if (_sleepStartTime != null) {
      final now = DateTime.now();
      final duration = now.difference(_sleepStartTime!);
      double hours = duration.inSeconds / 3600.0;
      if (hours < 0.05) {
        // Mock a realistic sleep duration of 7.8 hours for demo/short clicks
        hours = 7.8;
      }
      addSleepLog(
        double.parse(hours.toStringAsFixed(1)),
        4,
        '🙂',
        'Logged automatically via Sleep Mode',
      );
      _sleepStartTime = null;
      notifyListeners();
    }
  }

  // ─── ACTIONS ──────────────────────────────────────────────────────
  void addSleepLog(double hours, int energy, String mood, String notes) {
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final currentDay = dayNames[_logs.length % 7];
    final calculatedScore = ((hours / 8.0) * 85 + (energy * 3)).clamp(30.0, 100.0).round();

    _logs.add(SleepLog(
      day: currentDay,
      hours: hours,
      efficiency: (80 + (energy * 3.5)).clamp(50, 100).round(),
      score: calculatedScore,
      mood: mood,
      energy: energy,
      notes: notes,
      timestamp: DateTime.now(),
    ));

    _sleepScore = calculatedScore;
    _streaks['sleep'] = (_streaks['sleep'] ?? 0) + 1;
    _evaluateBadges();
    notifyListeners();
  }

  void logCaffeineCup() {
    _habits.caffeine++;
    if (_habits.caffeine > 3) {
      _sleepScore = (_sleepScore - 3).clamp(0, 100);
      _badges[1].isUnlocked = false;
    }
    notifyListeners();
  }

  void logWaterIntake(int ml) {
    _habits.water += ml;
    if (_habits.water >= 2000) {
      _badges[2].isUnlocked = true;
      _sleepScore = (_sleepScore + 2).clamp(0, 100);
    }
    notifyListeners();
  }

  void toggleMeditation() {
    _habits.meditated = !_habits.meditated;
    _sleepScore = (_sleepScore + (_habits.meditated ? 3 : -3)).clamp(0, 100);
    notifyListeners();
  }

  void toggleExercise() {
    _habits.exercise = !_habits.exercise;
    notifyListeners();
  }

  // ─── MOCK DATA GENERATION ─────────────────────────────────────────
  void generateMockBiometricData() {
    final random = Random(42);
    final now = DateTime.now();
    final bedtime = DateTime(now.year, now.month, now.day - 1, 22, 30);

    // Generate sleep stages (8 hours, 30-min intervals)
    _stageTimeline = [];
    final stages = [SleepStage.light, SleepStage.light, SleepStage.deep, SleepStage.deep,
      SleepStage.light, SleepStage.rem, SleepStage.light, SleepStage.deep,
      SleepStage.deep, SleepStage.light, SleepStage.rem, SleepStage.light,
      SleepStage.awake, SleepStage.light, SleepStage.deep, SleepStage.light];

    for (int i = 0; i < stages.length; i++) {
      _stageTimeline.add(SleepStagePoint(
        time: bedtime.add(Duration(minutes: i * 30)),
        stage: stages[i],
      ));
    }

    // Generate heart rate data points aligned with sleep
    _hrTimeline = [];
    for (int i = 0; i < stages.length; i++) {
      int baseBpm;
      switch (stages[i]) {
        case SleepStage.deep:
          baseBpm = 52 + random.nextInt(8);
          break;
        case SleepStage.light:
          baseBpm = 58 + random.nextInt(10);
          break;
        case SleepStage.rem:
          baseBpm = 62 + random.nextInt(12);
          break;
        case SleepStage.awake:
          baseBpm = 70 + random.nextInt(15);
          break;
      }
      _hrTimeline.add(HeartRatePoint(
        time: bedtime.add(Duration(minutes: i * 30)),
        bpm: baseBpm,
      ));
    }

    // Latest HR session summary
    final allBpms = _hrTimeline.map((p) => p.bpm).toList();
    _latestHR = HRSession(
      date: now,
      restingHR: allBpms.reduce(min),
      maxHR: allBpms.reduce(max),
      avgHR: (allBpms.reduce((a, b) => a + b) / allBpms.length).round(),
      minHR: allBpms.reduce(min),
      dataPoints: _hrTimeline,
    );

    notifyListeners();
  }

  void seedDemoLogs() {
    _logs.clear();
    _logs.addAll([
      SleepLog(day: 'Mon', hours: 8.2, efficiency: 95, score: 92, mood: '😀', energy: 5),
      SleepLog(day: 'Tue', hours: 7.8, efficiency: 89, score: 81, mood: '🙂', energy: 4),
      SleepLog(day: 'Wed', hours: 8.5, efficiency: 96, score: 95, mood: '😀', energy: 5),
      SleepLog(day: 'Thu', hours: 8.1, efficiency: 91, score: 86, mood: '🙂', energy: 4),
      SleepLog(day: 'Fri', hours: 8.9, efficiency: 98, score: 97, mood: '😀', energy: 5),
      SleepLog(day: 'Sat', hours: 9.2, efficiency: 99, score: 99, mood: '😀', energy: 5),
      SleepLog(day: 'Sun', hours: 8.4, efficiency: 94, score: 90, mood: '🙂', energy: 4),
    ]);
    _sleepScore = 93;
    _habits.meditated = true;
    _habits.water = 2400;
    _habits.caffeine = 1;
    _streaks['sleep'] = 7;
    _evaluateBadges();
    generateMockBiometricData();
    notifyListeners();
  }

  void _evaluateBadges() {
    if (_logs.length >= 7) _badges[3].isUnlocked = true;
    if (_habits.caffeine <= 2) _badges[1].isUnlocked = true;
    if (_habits.water >= 2000) _badges[2].isUnlocked = true;
  }

  void resetState() {
    _sleepScore = 82;
    _logs.clear();
    _logs.addAll([
      SleepLog(day: 'Mon', hours: 7.2, efficiency: 85, score: 76, mood: '😐', energy: 3),
      SleepLog(day: 'Tue', hours: 8.0, efficiency: 92, score: 88, mood: '🙂', energy: 4),
      SleepLog(day: 'Wed', hours: 6.5, efficiency: 78, score: 65, mood: '😴', energy: 2),
      SleepLog(day: 'Thu', hours: 7.8, efficiency: 89, score: 82, mood: '🙂', energy: 4),
      SleepLog(day: 'Fri', hours: 8.2, efficiency: 94, score: 91, mood: '😀', energy: 5),
    ]);
    _habits.caffeine = 2;
    _habits.water = 1200;
    _habits.meditated = false;
    _habits.exercise = false;
    _streaks['sleep'] = 3;
    _streaks['caffeine'] = 4;
    _badges[0].isUnlocked = true;
    _badges[1].isUnlocked = false;
    _badges[2].isUnlocked = false;
    _badges[3].isUnlocked = false;
    notifyListeners();
  }
}
