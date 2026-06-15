import 'package:flutter/material.dart';
import '../models/user_profile.dart';

/// Manages leaderboard and community challenge data.
class CommunityProvider with ChangeNotifier {
  // ─── CHALLENGE STATE ──────────────────────────────────────────────
  String _challengeTitle = '7 Days of 8+ Hours Sleep';
  int _challengeCurrentDay = 4;
  int _challengeTotalDays = 7;

  String get challengeTitle => _challengeTitle;
  int get challengeCurrentDay => _challengeCurrentDay;
  int get challengeTotalDays => _challengeTotalDays;
  double get challengeProgress => _challengeCurrentDay / _challengeTotalDays;

  // ─── LEADERBOARD ──────────────────────────────────────────────────
  final List<LeaderboardEntry> _leaderboard = const [
    LeaderboardEntry(name: 'Sarah', initials: 'S', sleepScore: 96, streak: 12, rank: 1),
    LeaderboardEntry(name: 'Marcus', initials: 'M', sleepScore: 93, streak: 8, rank: 2),
    LeaderboardEntry(name: 'You', initials: 'Y', sleepScore: 82, streak: 3, rank: 3, isCurrentUser: true),
    LeaderboardEntry(name: 'Alex', initials: 'A', sleepScore: 78, streak: 5, rank: 4),
    LeaderboardEntry(name: 'Priya', initials: 'P', sleepScore: 75, streak: 2, rank: 5),
    LeaderboardEntry(name: 'Jordan', initials: 'J', sleepScore: 71, streak: 1, rank: 6),
    LeaderboardEntry(name: 'Emma', initials: 'E', sleepScore: 68, streak: 4, rank: 7),
    LeaderboardEntry(name: 'Kai', initials: 'K', sleepScore: 64, streak: 0, rank: 8),
  ];

  List<LeaderboardEntry> get leaderboard => _leaderboard;

  // ─── STATS ────────────────────────────────────────────────────────
  int get activeFriends => _leaderboard.length;
  int get groupAverage {
    if (_leaderboard.isEmpty) return 0;
    return (_leaderboard.map((e) => e.sleepScore).reduce((a, b) => a + b) / _leaderboard.length).round();
  }

  int get userRank => _leaderboard.firstWhere((e) => e.isCurrentUser).rank;

  // ─── ACTIONS ──────────────────────────────────────────────────────
  void incrementChallengeDay() {
    if (_challengeCurrentDay < _challengeTotalDays) {
      _challengeCurrentDay++;
      notifyListeners();
    }
  }

  void updateUserScore(int newScore) {
    // In real app, this would update via API
    notifyListeners();
  }
}
